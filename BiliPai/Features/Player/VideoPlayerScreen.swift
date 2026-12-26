import SwiftUI
import AVKit

final class PiPHolder: NSObject, ObservableObject, AVPictureInPictureControllerDelegate {
    private var controller: AVPictureInPictureController?
    func attach(to layer: AVPlayerLayer) {
        guard AVPictureInPictureController.isPictureInPictureSupported(), controller == nil else { return }
        controller = AVPictureInPictureController(playerLayer: layer)
        controller?.delegate = self
    }
    func toggle() {
        guard let controller else { return }
        if controller.isPictureInPictureActive { controller.stopPictureInPicture() }
        else { controller.startPictureInPicture() }
    }
}

struct VideoPlayerScreen: View {
    let bvid: String
    let cid: Int
    let aid: Int
    let title: String
    let api: BiliAPI
    let vault: CredentialVault
    @StateObject private var engine = DualStreamEngine()
    @StateObject private var model: PlayerModel
    @StateObject private var pip = PiPHolder()
    @State private var controlsVisible = true
    @State private var showingQuality = false
    @State private var showingSubtitlePicker = false
    @State private var importingSubtitle = false
    @State private var screenshotToast: String?
    @State private var showClipStudio = false
    @Environment(\.dismiss) private var dismiss

    init(bvid: String, cid: Int, aid: Int, title: String, api: BiliAPI, vault: CredentialVault) {
        self.bvid = bvid
        self.cid = cid
        self.aid = aid
        self.title = title
        self.api = api
        self.vault = vault
        let eng = DualStreamEngine()
        _engine = StateObject(wrappedValue: eng)
        _model = StateObject(wrappedValue: PlayerModel(api: api, engine: eng, vault: vault, bvid: bvid, cid: cid, aid: aid))
    }

    private struct QualityOption: Identifiable {
        let qn: Int
        let name: String
        var id: Int { qn }
    }
    private let qualities: [QualityOption] = [
        QualityOption(qn: 16, name: "360P"), QualityOption(qn: 32, name: "480P"),
        QualityOption(qn: 64, name: "720P"), QualityOption(qn: 80, name: "1080P"),
        QualityOption(qn: 112, name: "1080P+"), QualityOption(qn: 116, name: "4K")
    ]

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            GeometryReader { geo in
                ZStack {
                    VideoLayerView(engine: engine) { layer in
                        pip.attach(to: layer)
                    }
                    if model.danmakuVisible {
                        DanmakuCanvas(
                            lanes: model.lanes,
                            currentTime: engine.currentTime,
                            opacity: vault.danmakuOpacity
                        )
                    }
                    if let cue = model.currentSubtitleText(at: engine.currentTime) {
                        Text(cue)
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 10).padding(.vertical, 5)
                            .background(.black.opacity(0.62), in: RoundedRectangle(cornerRadius: 8))
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.bottom, 92)
                            .allowsHitTesting(false)
                    }
                }
                .onAppear { model.setCanvasWidth(geo.size.width) }
                .onChange(of: geo.size.width) { _, newWidth in model.setCanvasWidth(newWidth) }
            }
            .ignoresSafeArea()
            .onTapGesture { withAnimation { controlsVisible.toggle() } }

            if engine.isLoading || model.loading {
                ProgressView().tint(.white)
            }
            if let error = model.errorMessage {
                VStack(spacing: 12) {
                    Text(error).font(.footnote).foregroundStyle(.white).multilineTextAlignment(.center)
                    Button("重试") { Task { await model.load() } }.buttonStyle(.borderedProminent)
                }
                .padding(24)
            }

            if controlsVisible {
                controlsOverlay
            }
        }
        .statusBarHidden(true)
        .fileImporter(isPresented: $importingSubtitle, allowedContentTypes: [.plainText, .data]) { result in
            if case .success(let url) = result { model.importLocalSubtitle(url: url) }
        }
        .sheet(isPresented: $showClipStudio) {
            if let videoURL = model.videoSourceURL {
                ClipStudioSheet(videoURL: videoURL, audioURL: model.audioSourceURL, title: title,
                                currentTime: engine.currentTime, totalDuration: max(engine.duration, 1),
                                cookie: vault.cookieHeader)
            }
        }
        .task { await model.load() }
        .onDisappear {
            model.saveProgress()
            engine.unload()
        }
    }

    private var controlsOverlay: some View {
        VStack {
            HStack(spacing: 12) {
                Button { dismiss() } label: {
                    Image(systemName: "chevron.left").font(.title3).foregroundStyle(.white)
                }
                Text(title).font(.subheadline.weight(.semibold)).foregroundStyle(.white).lineLimit(1)
                if let online = model.onlineCount {
                    Text("\(compactCount(online))人在看").font(.caption2).foregroundStyle(.white.opacity(0.75))
                }
                Spacer()
                AirPlayRoutePicker().frame(width: 28, height: 28)
                Button { pip.toggle() } label: {
                    Image(systemName: "pip.enter").foregroundStyle(.white)
                }
                Button { showClipStudio = true } label: {
                    Image(systemName: "scissors").foregroundStyle(model.videoSourceURL != nil ? .white : .white.opacity(0.4))
                }
                .disabled(model.videoSourceURL == nil)
                Button {
                    Task {
                        let ok = await ScreenshotSaver.saveCard(title: title, time: engine.currentTime)
                        screenshotToast = ok ? "已保存截图到相册" : "截图保存失败，请允许相册权限"
                    }
                } label: {
                    Image(systemName: "camera").foregroundStyle(.white)
                }
                Button { showingSubtitlePicker.toggle() } label: {
                    Image(systemName: "captions.bubble").foregroundStyle(model.selectedSubtitle != nil || !model.localCues.isEmpty ? BiliPalette.rose : .white)
                }
                Button { showingQuality.toggle() } label: {
                    Text(qualityName(model.currentQuality)).font(.caption.weight(.bold)).foregroundStyle(.white)
                        .padding(.horizontal, 8).padding(.vertical, 4)
                        .background(.black.opacity(0.45), in: Capsule())
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .background(LinearGradient(colors: [.black.opacity(0.7), .clear], startPoint: .top, endPoint: .bottom))
            if let screenshotToast {
                Text(screenshotToast).font(.caption2).foregroundStyle(.white.opacity(0.9))
                    .padding(.top, 4)
            }
            if let notice = model.resumeNotice {
                Text(notice).font(.caption2).foregroundStyle(BiliPalette.rose)
                    .padding(.top, 2)
            }

            Spacer()

            if showingSubtitlePicker {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        Button { showingSubtitlePicker = false; Task { await model.selectSubtitle(nil) } } label: {
                            Text("关闭字幕").font(.caption.weight(.semibold)).foregroundStyle(.white)
                                .padding(.horizontal, 12).padding(.vertical, 7)
                                .background(.black.opacity(0.6), in: Capsule())
                        }
                        ForEach(model.subtitleTracks) { track in
                            Button {
                                showingSubtitlePicker = false
                                Task { await model.selectSubtitle(track) }
                            } label: {
                                Text(track.lan_doc ?? track.lan ?? "字幕").font(.caption.weight(.semibold))
                                    .foregroundStyle(model.selectedSubtitle?.id == track.id ? .white : .secondary)
                                    .padding(.horizontal, 12).padding(.vertical, 7)
                                    .background(model.selectedSubtitle?.id == track.id ? BiliPalette.rose.opacity(0.9) : .black.opacity(0.55), in: Capsule())
                            }
                        }
                        Button { showingSubtitlePicker = false; importingSubtitle = true } label: {
                            Label("导入本地 SRT/VTT", systemImage: "folder.open")
                                .font(.caption.weight(.semibold)).foregroundStyle(.white)
                                .padding(.horizontal, 12).padding(.vertical, 7)
                                .background(.black.opacity(0.6), in: Capsule())
                        }
                    }
                    .padding(.horizontal, 16)
                }
                .padding(.bottom, 8)
            }

            if showingQuality {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(qualities) { option in
                            Button {
                                showingQuality = false
                                Task { await model.switchQuality(option.qn) }
                            } label: {
                                Text(option.name).font(.caption.weight(.semibold))
                                    .foregroundStyle(model.quality == option.qn ? .white : .secondary)
                                    .padding(.horizontal, 12).padding(.vertical, 7)
                                    .background(model.quality == option.qn ? BiliPalette.rose.opacity(0.9) : .black.opacity(0.55), in: Capsule())
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                }
                .padding(.bottom, 8)
            }

            VStack(spacing: 10) {
                Slider(value: Binding(
                    get: { engine.currentTime },
                    set: { engine.seek(to: $0) }
                ), in: 0...max(1, engine.duration))
                .tint(BiliPalette.rose)
                HStack(spacing: 16) {
                    Button { engine.toggle() } label: {
                        Image(systemName: engine.isPlaying ? "pause.fill" : "play.fill")
                            .font(.title2).foregroundStyle(.white)
                    }
                    Text(formatTime(engine.currentTime)).font(.caption2.monospacedDigit()).foregroundStyle(.white)
                    Text("/ \(formatTime(engine.duration))").font(.caption2.monospacedDigit()).foregroundStyle(.white.opacity(0.7))
                    Spacer()
                    Button { model.toggleDanmaku() } label: {
                        Image(systemName: model.danmakuVisible ? "bubble.left.and.bubble.right.fill" : "bubble.left.and.bubble.right")
                            .foregroundStyle(model.danmakuVisible ? BiliPalette.rose : .white)
                    }
                    Menu {
                        ForEach([0.75, 1.0, 1.25, 1.5, 2.0], id: \.self) { rate in
                            Button("\(rate, specifier: "%.2f")x") { engine.setRate(Float(rate)) }
                        }
                    } label: {
                        Text("倍速").font(.caption.weight(.semibold)).foregroundStyle(.white)
                    }
                }
                HStack(spacing: 8) {
                    TextField("发条弹幕…", text: $model.danmakuDraft)
                        .textFieldStyle(.roundedBorder)
                    Button { Task { await model.sendDanmaku() } } label: {
                        Image(systemName: "paperplane.fill").foregroundStyle(BiliPalette.rose)
                    }
                    .disabled(model.danmakuDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
                if let toast = model.danmakuToast {
                    Text(toast).font(.caption2).foregroundStyle(.white.opacity(0.85))
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 16)
            .background(LinearGradient(colors: [.clear, .black.opacity(0.78)], startPoint: .top, endPoint: .bottom))
        }
    }

    private func qualityName(_ qn: Int) -> String {
        qualities.first { $0.qn == qn }?.name ?? "\(qn)"
    }

    private func formatTime(_ t: TimeInterval) -> String {
        guard t.isFinite, t >= 0 else { return "00:00" }
        let total = Int(t)
        if total >= 3600 {
            return String(format: "%02d:%02d:%02d", total / 3600, (total % 3600) / 60, total % 60)
        }
        return String(format: "%02d:%02d", total / 60, total % 60)
    }
}