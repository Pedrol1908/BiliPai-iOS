import SwiftUI
import AVKit
import UIKit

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

/// 播放器入口：管理分P切换与自动连播下一P（适配上游「自动连播 / 分P」设置）
struct VideoPlayerScreen: View {
    let bvid: String
    let aid: Int
    let api: BiliAPI
    let vault: CredentialVault
    let pages: [VideoPage]
    let upName: String
    let coverURL: String?
    let epID: Int
    private let initialCID: Int
    @State private var index: Int
    @State private var currentTitle: String

    init(bvid: String, cid: Int, aid: Int, title: String, api: BiliAPI, vault: CredentialVault, pages: [VideoPage] = [], upName: String = "", coverURL: String? = nil, epID: Int = 0) {
        self.bvid = bvid
        self.aid = aid
        self.api = api
        self.vault = vault
        self.pages = pages
        self.upName = upName
        self.coverURL = coverURL
        self.epID = epID
        self.initialCID = cid
        let found = pages.firstIndex(where: { $0.cid?.value == cid }) ?? 0
        _index = State(initialValue: pages.isEmpty ? 0 : found)
        _currentTitle = State(initialValue: title)
    }

    private var activeCID: Int {
        if pages.indices.contains(index), let cid = pages[index].cid?.value { return cid }
        return initialCID
    }

    var body: some View {
        let hasNext = pages.indices.contains(index + 1)
        PlayerContent(bvid: bvid, cid: activeCID, aid: aid, title: currentTitle, api: api, vault: vault, hasNext: hasNext, upName: upName, coverURL: coverURL, epID: epID) {
            guard pages.indices.contains(index + 1) else { return }
            index += 1
            if let part = pages[index].part, !part.isEmpty {
                currentTitle = part
            } else {
                currentTitle = "P\(pages[index].page?.value ?? index + 1)"
            }
        }
        .id(activeCID)
    }
}

struct PlayerContent: View {
    let bvid: String
    let cid: Int
    let aid: Int
    let title: String
    let api: BiliAPI
    let vault: CredentialVault
    let hasNext: Bool
    let upName: String
    let coverURL: String?
    let epID: Int
    let onNext: () -> Void
    @StateObject private var engine = DualStreamEngine()
    @StateObject private var model: PlayerModel
    @ObservedObject private var speedOptions = SpeedOptionsStore.shared
    @ObservedObject private var subtitleDisplay = SubtitleDisplaySettings.shared
    @AppStorage("bilipai.player.fillMode") private var videoFillMode = false
    @AppStorage("bilipai.playback.weakPrompt") private var weakNetworkPrompt = true
    @StateObject private var pip = PiPHolder()
    @State private var controlsVisible = true
    @State private var showingQuality = false
    @State private var showingSubtitlePicker = false
    @State private var importingSubtitle = false
    @State private var screenshotToast: String?
    @State private var showClipStudio = false
    @State private var showPostcard = false
    @State private var showOcr = false
    @State private var showDanmakuList = false
    @State private var showDanmakuFilter = false
    @State private var subtitleExportURL: URL?
    @State private var showSubtitleExport = false
    @State private var subtitleExportError: String?
    @State private var longPressActive = false
    @State private var seekToast: String?
    @State private var gestureHUD: String?
    @State private var dragStartValue: Double?
    @State private var dragKind = ""
    @State private var playerSize: CGSize = .zero
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase

    init(bvid: String, cid: Int, aid: Int, title: String, api: BiliAPI, vault: CredentialVault, hasNext: Bool = false, upName: String = "", coverURL: String? = nil, epID: Int = 0, onNext: @escaping () -> Void = {}) {
        self.bvid = bvid
        self.cid = cid
        self.aid = aid
        self.title = title
        self.api = api
        self.vault = vault
        self.hasNext = hasNext
        self.upName = upName
        self.coverURL = coverURL
        self.epID = epID
        self.onNext = onNext
        let eng = DualStreamEngine()
        _engine = StateObject(wrappedValue: eng)
        _model = StateObject(wrappedValue: PlayerModel(api: api, engine: eng, vault: vault, bvid: bvid, cid: cid, aid: aid, epID: epID))
    }

    private var qualityOptions: [PlayerQualityOption] {
        model.availableQualities.isEmpty ? PlayerModel.defaultQualities : model.availableQualities
    }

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
                    if let cue = model.currentSubtitleText(at: engine.currentTime - subtitleDisplay.delaySeconds) {
                        Text(cue)
                            .font(.system(size: 15 * subtitleDisplay.fontScale, weight: .medium))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 10).padding(.vertical, 5)
                            .background(.black.opacity(subtitleDisplay.backgroundOpacity), in: RoundedRectangle(cornerRadius: 8))
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.bottom, 92)
                            .allowsHitTesting(false)
                    }
                }
                .onAppear {
                    model.setCanvasSize(geo.size)
                    playerSize = geo.size
                    engine.videoGravity = videoFillMode ? .resizeAspectFill : .resizeAspect
                }
                .onChange(of: geo.size) { _, newSize in
                    model.setCanvasSize(newSize)
                    playerSize = newSize
                }
            }
            .ignoresSafeArea()
            .gesture(
                SpatialTapGesture(count: 2)
                    .onEnded { value in handleDoubleTap(at: value.location) }
                    .exclusively(before: SpatialTapGesture(count: 1).onEnded { _ in
                        withAnimation { controlsVisible.toggle() }
                    })
            )
            .simultaneousGesture(
                DragGesture(minimumDistance: 24)
                    .onChanged { value in handleVerticalDrag(value) }
                    .onEnded { _ in
                        dragStartValue = nil
                        dragKind = ""
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                            withAnimation { gestureHUD = nil }
                        }
                    }
            )
            .onLongPressGesture(minimumDuration: 0.3, maximumDistance: 40, pressing: { pressing in
                if pressing {
                    if vault.longPressSpeed && !longPressActive {
                        longPressActive = true
                        model.beginLongPressSpeed()
                    }
                } else if longPressActive {
                    longPressActive = false
                    model.endLongPressSpeed()
                }
            }, perform: {})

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
            if weakNetworkPrompt, engine.isWeakNetwork {
                VStack {
                    HStack(spacing: 6) {
                        Image(systemName: "wifi.exclamationmark")
                        Text("网络波动，正在缓冲…")
                    }
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12).padding(.vertical, 7)
                    .background(.black.opacity(0.65), in: Capsule())
                    .padding(.top, 60)
                    Spacer()
                }
                .allowsHitTesting(false)
                .transition(.opacity)
            }

            if controlsVisible {
                controlsOverlay
            }
            if let toast = seekToast {
                Text(toast)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12).padding(.vertical, 6)
                    .background(.black.opacity(0.65), in: Capsule())
                    .allowsHitTesting(false)
            }
            if let hud = gestureHUD {
                Text(hud)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12).padding(.vertical, 6)
                    .background(.black.opacity(0.65), in: Capsule())
                    .offset(y: 38)
                    .allowsHitTesting(false)
            }
            if longPressActive {
                Text("2x 快进中")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12).padding(.vertical, 6)
                    .background(.black.opacity(0.65), in: Capsule())
                    .padding(.top, 70)
                    .frame(maxHeight: .infinity, alignment: .top)
                    .allowsHitTesting(false)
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
        .sheet(isPresented: $showPostcard) {
            PostcardStudioSheet(
                videoURL: model.videoSourceURL, coverURL: coverURL, title: title, upName: upName,
                position: engine.currentTime, nearby: model.nearbyDanmaku(at: engine.currentTime), bvid: bvid
            )
        }
        .sheet(isPresented: $showOcr) {
            VideoFrameOcrSheet(videoURL: model.videoSourceURL, coverURL: coverURL, position: engine.currentTime)
        }
        .sheet(isPresented: $showDanmakuList) {
            DanmakuListSheet(items: model.danmakuList(), cid: cid, title: title) { time in
                engine.seek(to: time)
            }
        }
        .sheet(isPresented: $showDanmakuFilter) {
            NavigationStack {
                DanmakuFilterSettingsView()
                    .navigationTitle("弹幕关键词屏蔽")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("完成") { showDanmakuFilter = false } } }
            }
        }
        .sheet(isPresented: $showSubtitleExport) {
            if let subtitleExportURL { ShareSheet(items: [subtitleExportURL]) }
        }
        .alert("字幕导出失败", isPresented: Binding(
            get: { subtitleExportError != nil },
            set: { if !$0 { subtitleExportError = nil } }
        )) {
            Button("好", role: .cancel) { subtitleExportError = nil }
        } message: {
            Text(subtitleExportError ?? "")
        }
        .task { await model.load() }
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
        .onChange(of: engine.currentTime) { _, time in
            if let a = model.loopA, let b = model.loopB, b - a >= 0.5, time >= b {
                engine.seek(to: a)
            }
        }
        .onChange(of: engine.isPlaying) { _, playing in
            if !playing, engine.duration > 0, engine.currentTime >= engine.duration - 1.0 {
                if model.isAbLoopActive, let a = model.loopA {
                    engine.seek(to: a)
                    engine.play()
                    return
                }
                if vault.autoPlayNext, hasNext {
                    onNext()
                }
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background && !vault.backgroundPlayback {
                engine.pause()
            }
        }
        .onDisappear {
            if longPressActive { model.endLongPressSpeed() }
            model.saveProgress()
            if engine.currentTime > 5, !IncognitoSettings.shared.enabled {
                LastPlaybackStore.shared.save(bvid: bvid, cid: cid, aid: aid, title: title, time: engine.currentTime)
            }
            engine.unload()
        }
    }

    private func exportSubtitle(_ format: SubtitleExportFormat) {
        let content = format == .srt
            ? SubtitleExportCodec.encodeSRT(entries: model.subtitleEntries, localCues: model.localCues)
            : SubtitleExportCodec.encodeVTT(entries: model.subtitleEntries, localCues: model.localCues)
        guard !content.isEmpty else {
            subtitleExportError = "当前没有可导出的字幕"
            return
        }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("subtitle.\(format.fileExtension)")
        do {
            try content.write(to: url, atomically: true, encoding: .utf8)
            subtitleExportURL = url
            showSubtitleExport = true
        } catch {
            subtitleExportError = error.localizedDescription
        }
    }

    private var abLoopLabel: String {
        if model.isAbLoopActive { return "AB 循环中" }
        if model.loopA != nil { return "AB A✓" }
        return "AB"
    }

    /// 视频区域上下拖动调节亮度/音量（左半区亮度、右半区音量；适配上游播放器垂直滑动手势）
    private func handleVerticalDrag(_ value: DragGesture.Value) {
        guard vault.verticalGestureEnabled else { return }
        guard abs(value.translation.height) > abs(value.translation.width) else { return }
        if dragStartValue == nil {
            let leftSide = value.startLocation.x < playerSize.width / 2
            dragKind = leftSide ? "brightness" : "volume"
            dragStartValue = leftSide ? Double(UIScreen.main.brightness) : Double(engine.volume)
        }
        let span = max(1, Double(playerSize.height))
        let delta = Double(-value.translation.height) / span * 1.2
        let updated = min(1, max(0, (dragStartValue ?? 0) + delta))
        if dragKind == "brightness" {
            UIScreen.main.brightness = CGFloat(updated)
            gestureHUD = "亮度 \(Int(updated * 100))%"
        } else {
            engine.volume = Float(updated)
            gestureHUD = "音量 \(Int(updated * 100))%"
        }
    }

    /// 双击画面左右半区快退/快进 10 秒（适配上游双击快进快退手势）
    private func handleDoubleTap(at location: CGPoint) {
        guard vault.doubleTapSeekEnabled else { return }
        let forward = location.x >= playerSize.width / 2
        let delta: TimeInterval = 10
        let target: TimeInterval
        if forward {
            let upper = engine.duration > 0 ? engine.duration : engine.currentTime + delta
            target = min(upper, engine.currentTime + delta)
        } else {
            target = max(0, engine.currentTime - delta)
        }
        engine.seek(to: target)
        let message = forward ? "快进 10 秒" : "快退 10 秒"
        withAnimation { seekToast = message }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            if seekToast == message { withAnimation { seekToast = nil } }
        }
    }

    private func onlineCountLabel(_ online: Int) -> String {
        resolveDisplayedOnlineCount(onlineCount: "\(compactCount(online))人在看", showOnlineCount: true)
    }

    private var controlsOverlay: some View {
        VStack {
            HStack(spacing: 12) {
                Button { dismiss() } label: {
                    Image(systemName: "chevron.left").font(.title3).foregroundStyle(.white)
                }
                Text(title).font(.subheadline.weight(.semibold)).foregroundStyle(.white).lineLimit(1)
                if let online = model.onlineCount {
                    Text(onlineCountLabel(online)).font(.caption2).foregroundStyle(.white.opacity(0.75))
                }
                if hasNext {
                    Button { onNext() } label: {
                        Image(systemName: "forward.end.fill").foregroundStyle(.white)
                    }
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
                Menu {
                    Button { showPostcard = true } label: { Label("台词明信片", systemImage: "photo.on.rectangle") }
                    Button { showOcr = true } label: { Label("识别画面文字", systemImage: "text.viewfinder") }
                    Button { showDanmakuList = true } label: { Label("弹幕列表", systemImage: "list.bullet") }
                    Button { showDanmakuFilter = true } label: { Label("弹幕关键词屏蔽", systemImage: "text.badge.xmark") }
                    if !model.subtitleEntries.isEmpty || !model.localCues.isEmpty {
                        Button { exportSubtitle(.srt) } label: { Label("导出字幕 SRT", systemImage: "captions.bubble") }
                        Button { exportSubtitle(.vtt) } label: { Label("导出字幕 VTT", systemImage: "captions.bubble") }
                    }
                } label: {
                    Image(systemName: "photo.on.rectangle").foregroundStyle(.white)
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
                                Text(track.lanDoc ?? track.lan ?? "字幕").font(.caption.weight(.semibold))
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
                        ForEach(qualityOptions) { option in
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
                if !model.chapters.isEmpty {
                    HStack(spacing: 8) {
                        if let chapter = model.currentChapter(at: engine.currentTime) {
                            Text(chapter.content ?? "章节")
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(.white)
                                .lineLimit(1)
                        }
                        Spacer()
                        Menu {
                            ForEach(Array(model.chapters.enumerated()), id: \.offset) { idx, chapter in
                                Button {
                                    engine.seek(to: TimeInterval(chapter.from?.value ?? 0))
                                } label: {
                                    Text("\(idx + 1). \(chapter.content ?? "章节") \(formatTime(TimeInterval(chapter.from?.value ?? 0)))")
                                }
                            }
                        } label: {
                            Label("章节", systemImage: "list.bullet")
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(.white)
                        }
                    }
                }
                Slider(value: Binding(
                    get: {
                        Double(resolveProgressBarFractionSpec(positionMs: Int64(engine.currentTime * 1000), durationMs: Int64(engine.duration * 1000)))
                    },
                    set: { fraction in
                        let targetMs = resolveSeekTargetFromFractionSpec(fraction: Float(fraction), durationMs: Int64(engine.duration * 1000))
                        engine.seek(to: TimeInterval(targetMs) / 1000.0)
                    }
                ), in: 0...1)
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
                        ForEach(speedOptions.options, id: \.self) { rate in
                            Button {
                                model.setRate(Float(rate))
                            } label: {
                                if abs(model.currentRate - rate) < 0.01 {
                                    Label("\(rate, specifier: "%.2f")x", systemImage: "checkmark")
                                } else {
                                    Text("\(rate, specifier: "%.2f")x")
                                }
                            }
                        }
                    } label: {
                        Text("倍速").font(.caption.weight(.semibold)).foregroundStyle(.white)
                    }
                    Button {
                        videoFillMode.toggle()
                        engine.videoGravity = videoFillMode ? .resizeAspectFill : .resizeAspect
                    } label: {
                        Text(videoFillMode ? "填充" : "适应").font(.caption.weight(.semibold)).foregroundStyle(.white)
                    }
                    Menu {
                        Button("设置 A 点") { model.setLoopPointA() }
                        Button("设置 B 点") { model.setLoopPointB() }
                        if model.loopA != nil || model.loopB != nil {
                            Button("清除 AB 循环", role: .destructive) { model.clearAbLoop() }
                        }
                    } label: {
                        Text(abLoopLabel).font(.caption.weight(.semibold)).foregroundStyle(model.isAbLoopActive ? BiliPalette.rose : .white)
                    }
                }
                HStack(spacing: 8) {
                    Menu {
                        Section("颜色") {
                            ForEach(0..<Self.danmakuColors.count, id: \.self) { idx in
                                let item = Self.danmakuColors[idx]
                                Button {
                                    model.danmakuColor = item.value
                                } label: {
                                    Label(item.name, systemImage: model.danmakuColor == item.value ? "checkmark.circle.fill" : "circle")
                                }
                            }
                        }
                        Section("位置") {
                            Button("滚动") { model.danmakuMode = 1 }
                            Button("顶部") { model.danmakuMode = 5 }
                            Button("底部") { model.danmakuMode = 4 }
                        }
                    } label: {
                        Image(systemName: "circle.fill")
                            .foregroundStyle(danmakuColor(model.danmakuColor))
                    }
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

    private static let danmakuColors: [(name: String, value: UInt32)] = [
        ("白色", 0xFFFFFF), ("红色", 0xFF5252), ("橙色", 0xFF9800), ("黄色", 0xFFEB3B),
        ("绿色", 0x4CAF50), ("蓝色", 0x2196F3), ("紫色", 0x9C27B0), ("粉色", 0xE91E63)
    ]

    private func danmakuColor(_ value: UInt32) -> Color {
        Color(
            red: Double((value >> 16) & 0xFF) / 255.0,
            green: Double((value >> 8) & 0xFF) / 255.0,
            blue: Double(value & 0xFF) / 255.0
        )
    }

    private func qualityName(_ qn: Int) -> String {
        qualityOptions.first { $0.qn == qn }?.name ?? PlayerModel.defaultQualityName(qn)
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