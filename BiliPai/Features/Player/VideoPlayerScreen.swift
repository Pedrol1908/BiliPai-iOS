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
        .task { await model.load() }
        .onDisappear { engine.unload() }
    }

    private var controlsOverlay: some View {
        VStack {
            HStack(spacing: 12) {
                Button { dismiss() } label: {
                    Image(systemName: "chevron.left").font(.title3).foregroundStyle(.white)
                }
                Text(title).font(.subheadline.weight(.semibold)).foregroundStyle(.white).lineLimit(1)
                Spacer()
                AirPlayRoutePicker().frame(width: 28, height: 28)
                Button { pip.toggle() } label: {
                    Image(systemName: "pip.enter").foregroundStyle(.white)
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

            Spacer()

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