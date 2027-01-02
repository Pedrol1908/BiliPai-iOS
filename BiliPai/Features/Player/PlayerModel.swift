import Foundation

struct PlayerQualityOption: Identifiable, Equatable {
    let qn: Int
    let name: String
    var id: Int { qn }
}

@MainActor
final class PlayerModel: ObservableObject {
    @Published private(set) var loading = true
    @Published private(set) var errorMessage: String?
    @Published private(set) var quality = 80
    @Published private(set) var currentQuality = 0
    @Published private(set) var availableQualities: [PlayerQualityOption] = []
    @Published private(set) var lanes: [DanmakuLane] = []
    @Published var danmakuVisible = true
    @Published private(set) var subtitleTracks: [SubtitleTrack] = []
    @Published private(set) var chapters: [ViewPoint] = []
    @Published var selectedSubtitle: SubtitleTrack?
    @Published private(set) var subtitleEntries: [SubtitleEntry] = []
    @Published private(set) var localCues: [LocalSubtitleCue] = []
    @Published var danmakuDraft = ""
    @Published var danmakuColor: UInt32 = 0xFFFFFF
    @Published var danmakuMode: Int = 1
    @Published var danmakuToast: String?
    @Published private(set) var highlightedDanmakuCount = 0
    private var danmakuLoadGeneration: Int64 = 0
    @Published var resumeNotice: String?
    @Published private(set) var onlineCount: Int?
    @Published private(set) var videoSourceURL: String?
    @Published private(set) var audioSourceURL: String?
    @Published private(set) var currentRate: Double
    @Published private(set) var loopA: TimeInterval?
    @Published private(set) var loopB: TimeInterval?

    private let api: BiliAPI
    private let engine: DualStreamEngine
    private let vault: CredentialVault
    private let bvid: String
    private let cid: Int
    private let aid: Int
    private let epID: Int
    private var canvasWidth: CGFloat = 390
    private var canvasHeight: CGFloat = 220
    private var rawDanmaku: [DanmakuItem] = []
    private var progressTimer: Timer?
    private var lastReportTime: TimeInterval = 0
    private var savedRateBeforeLongPress: Float?
    private var manualQuality = false

    static let defaultQualities: [PlayerQualityOption] = [
        PlayerQualityOption(qn: 16, name: "360P"), PlayerQualityOption(qn: 32, name: "480P"),
        PlayerQualityOption(qn: 64, name: "720P"), PlayerQualityOption(qn: 80, name: "1080P"),
        PlayerQualityOption(qn: 112, name: "1080P+"), PlayerQualityOption(qn: 116, name: "4K"),
        PlayerQualityOption(qn: 120, name: "4K+"), PlayerQualityOption(qn: 125, name: "HDR"),
        PlayerQualityOption(qn: 126, name: "杜比视界"), PlayerQualityOption(qn: 127, name: "智能")
    ]

    static func defaultQualityName(_ qn: Int) -> String {
        defaultQualities.first { $0.qn == qn }?.name ?? "\(qn)"
    }

    private var progressKey: String { PlaybackProgressStore.key(bvid: epID > 0 ? "ep\(epID)" : bvid, cid: cid) }

    init(api: BiliAPI, engine: DualStreamEngine, vault: CredentialVault, bvid: String, cid: Int, aid: Int, epID: Int = 0) {
        self.api = api
        self.engine = engine
        self.vault = vault
        self.bvid = bvid
        self.cid = cid
        self.aid = aid
        self.epID = epID
        self.quality = vault.preferredQuality
        self.danmakuVisible = vault.danmakuEnabled
        self.currentRate = vault.defaultRate
    }

    func setCanvasWidth(_ width: CGFloat) {
        setCanvasSize(CGSize(width: width, height: canvasHeight))
    }

    func setCanvasSize(_ size: CGSize) {
        guard abs(size.width - canvasWidth) > 1 || abs(size.height - canvasHeight) > 1 else { return }
        canvasWidth = max(1, size.width)
        canvasHeight = max(1, size.height)
        guard !rawDanmaku.isEmpty else { return }
        rebuildLanes()
    }

    /// 统一按当前弹幕布局设置重建轨道（速度/字号/显示区域/行高/停留时长）
    private func rebuildLanes() {
        lanes = DanmakuScheduler.build(
            rawDanmaku,
            width: canvasWidth,
            height: canvasHeight,
            speed: vault.danmakuSpeed,
            fontScale: vault.danmakuFontScale,
            areaRatio: vault.danmakuDisplayArea,
            lineHeight: vault.danmakuLineHeight,
            staticDuration: vault.danmakuStaticDuration,
            staticToScroll: vault.danmakuStaticToScroll,
            massiveMode: vault.danmakuMassiveMode
        )
    }

    func load() async {
        loading = true
        errorMessage = nil
        do {
            let requestedQuality = (vault.autoHighestQuality && !manualQuality) ? 127 : quality
            let source: PlaybackSource
            if epID > 0 {
                source = try await api.bangumiPlayback(epID: epID, cid: cid, quality: requestedQuality)
            } else {
                source = try await api.playback(bvid: bvid, cid: cid, quality: requestedQuality)
            }
            let actualQuality = source.quality?.value ?? requestedQuality
            currentQuality = actualQuality
            let qns = (source.acceptQuality ?? []).compactMap { $0.value }
            let descriptions = source.acceptDescription ?? []
            if !qns.isEmpty {
                availableQualities = qns.enumerated().map { idx, qn in
                    let desc = idx < descriptions.count ? descriptions[idx].trimmingCharacters(in: .whitespacesAndNewlines) : ""
                    return PlayerQualityOption(qn: qn, name: desc.isEmpty ? Self.defaultQualityName(qn) : desc)
                }
            } else if availableQualities.isEmpty {
                availableQualities = Self.defaultQualities
            }
            if vault.autoHighestQuality && !manualQuality { quality = actualQuality }
            guard let (video, audio) = Self.pickStreams(from: source) else {
                throw BiliError.decoding("没有可用的播放流")
            }
            videoSourceURL = video
            audioSourceURL = audio
            try await engine.load(videoURL: video, audioURL: audio, mixWithOthers: !vault.audioFocusEnabled)
            let saved = PlaybackProgressStore.shared.progress(for: progressKey)
            if saved > 5 {
                engine.seek(to: saved)
                if vault.showResumeNotice {
                    resumeNotice = "已从上次位置 \(Int(saved))s 继续播放"
                }
            }
            if vault.autoPlayOnOpen {
                engine.play()
            }
            currentRate = Double(normalizeDanmakuPlaybackSpeed(Float(vault.defaultRate)))
            engine.setRate(Float(currentRate))
            startProgressTimer()
            danmakuLoadGeneration += 1
            let expectedDanmakuGeneration = danmakuLoadGeneration
            let fetchedDanmaku = await api.danmakuAll(cid: cid, aid: aid)
            if shouldApplyDanmakuManagerSpecLoadResult(expectedCid: Int64(cid), expectedGeneration: expectedDanmakuGeneration, currentCid: Int64(cid), currentGeneration: danmakuLoadGeneration) {
                var highlightCount = 0
                for item in fetchedDanmaku {
                    let blocked = DanmakuFilterStore.shared.blocks(item.content)
                    let jsBlocked = JSPluginRuntime.shared.shouldHideDanmaku(item.content)
                    if blocked || jsBlocked {
                        let lowered = item.content.lowercased()
                        let keyword = blocked ? DanmakuFilterStore.shared.keywords.first { !$0.isEmpty && lowered.contains($0) } : nil
                        FilterHistoryStore.shared.record(kind: "弹幕", reason: blocked ? "弹幕关键词屏蔽" : "JS 过滤器", text: item.content, keyword: keyword)
                    } else if DanmakuFilterStore.shared.highlightStyle(for: item.content) != nil {
                        highlightCount += 1
                    }
                }
                highlightedDanmakuCount = highlightCount
                rawDanmaku = fetchedDanmaku.filter {
                    !DanmakuFilterStore.shared.blocks($0.content)
                        && !JSPluginRuntime.shared.shouldHideDanmaku($0.content)
                }
            }
            rawDanmaku = DanmakuFilterPolicy.apply(rawDanmaku, options: DanmakuFilterPolicy.Options(
                allowScroll: vault.danmakuAllowScroll,
                allowTop: vault.danmakuAllowTop,
                allowBottom: vault.danmakuAllowBottom,
                allowColorful: vault.danmakuAllowColorful,
                allowSpecial: vault.danmakuAllowSpecial,
                mergeDuplicates: vault.danmakuMergeDuplicates,
                mergeWindowSeconds: vault.danmakuMergeWindow,
                mergeCountThreshold: 2
            ))
            rebuildLanes()
            if !bvid.isEmpty, let v2 = try? await api.playerV2(bvid: bvid, cid: cid) {
                chapters = (v2.viewPoints ?? []).sorted { ($0.from?.value ?? 0) < ($1.from?.value ?? 0) }
                subtitleTracks = v2.subtitle?.subtitles ?? []
            } else {
                chapters = []
                subtitleTracks = []
            }
            if !bvid.isEmpty, let info = try? await api.onlineCount(bvid: bvid, cid: cid) {
                onlineCount = info.total?.value ?? info.count?.value
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        loading = false
    }

    /// 播放器内切换倍速；开启「记住上次倍速」时同步写入默认倍速
    func setRate(_ rate: Float) {
        let clamped = normalizeDanmakuPlaybackSpeed(rate)
        engine.setRate(clamped)
        currentRate = Double(clamped)
        if vault.rememberLastRate { vault.defaultRate = Double(clamped) }
    }

    /// 长按画面临时 2 倍速（不写入「记住上次倍速」的默认值）
    func beginLongPressSpeed() {
        guard vault.longPressSpeed, savedRateBeforeLongPress == nil else { return }
        savedRateBeforeLongPress = Float(currentRate)
        engine.setRate(2.0)
    }

    func endLongPressSpeed() {
        guard let saved = savedRateBeforeLongPress else { return }
        savedRateBeforeLongPress = nil
        engine.setRate(saved)
    }

    /// AB 循环（适配上游 VideoAbLoopPolicy：A/B 点间隔至少 0.5 秒）
    var isAbLoopActive: Bool {
        guard let a = loopA, let b = loopB else { return false }
        return b - a >= 0.5
    }

    func setLoopPointA() {
        let t = engine.currentTime
        loopA = t
        if let b = loopB, b - t < 0.5 { loopB = nil }
    }

    func setLoopPointB() {
        let t = engine.currentTime
        guard let a = loopA, t - a >= 0.5 else {
            danmakuToast = PlayerToastPolicy.buildPlayerToastMessage("请先设置 A 点，且 B 点需晚于 A 点至少 0.5 秒").message
            return
        }
        loopB = t
    }

    func clearAbLoop() {
        loopA = nil
        loopB = nil
    }

    /// 弹幕列表（按出现时间升序，供弹幕列表面板展示/搜索/跳转）
    func danmakuList() -> [DanmakuItem] {
        rawDanmaku.sorted { $0.progress < $1.progress }
    }

    /// 当前播放时间附近 5 秒内的弹幕候选（去重、去除过短噪音，适配上游 selectNearbyPostcardDanmaku）
    func nearbyDanmaku(at time: TimeInterval, window: TimeInterval = 5, limit: Int = 6) -> [String] {
        let target = Int(time * 1000)
        let windowMs = Int(window * 1000)
        var candidates: [(Int, String)] = []
        for item in rawDanmaku {
            let distance = abs(item.progress - target)
            guard distance <= windowMs else { continue }
            let text = item.content.replacingOccurrences(of: "\n", with: " ").trimmingCharacters(in: .whitespacesAndNewlines)
            guard text.count >= 2 else { continue }
            candidates.append((distance, String(text.prefix(48))))
        }
        candidates.sort { $0.0 < $1.0 }
        var seen = Set<String>()
        var result: [String] = []
        for (_, text) in candidates {
            if seen.insert(text).inserted {
                result.append(text)
                if result.count >= limit { break }
            }
        }
        return result
    }

    /// 当前播放时间所在章节/看点（适配上游 ViewPointSegmentBar / ChapterListPanel）
    func currentChapter(at time: TimeInterval) -> ViewPoint? {
        for chapter in chapters {
            let from = TimeInterval(chapter.from?.value ?? 0)
            let to = (chapter.to?.value).map { TimeInterval($0) } ?? .greatestFiniteMagnitude
            if time >= from && time < max(to, from + 1) { return chapter }
        }
        return nil
    }

    func saveProgress() {
        guard !IncognitoSettings.shared.enabled else { return }
        let time = engine.currentTime
        PlaybackProgressStore.shared.save(time, for: progressKey)
        guard vault.isLoggedIn, aid > 0, time > 5, abs(time - lastReportTime) >= 15 else { return }
        lastReportTime = time
        Task { _ = try? await api.reportHistory(aid: aid, cid: cid, progress: Int(time)) }
    }

    private func startProgressTimer() {
        progressTimer?.invalidate()
        progressTimer = Timer.scheduledTimer(withTimeInterval: 5, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.saveProgress() }
        }
    }

    func switchQuality(_ qn: Int) async {
        guard qn != quality else { return }
        manualQuality = true
        quality = qn
        vault.preferredQuality = qn
        await load()
    }

    func sendDanmaku() async {
        let text = danmakuDraft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        let color = danmakuColor
        let mode = danmakuMode
        do {
            _ = try await api.sendDanmaku(cid: cid, aid: aid, text: text, color: color, mode: mode)
            danmakuDraft = ""
            danmakuToast = PlayerToastPolicy.buildPlayerToastMessage("弹幕已发送").message
            let item = DanmakuItem(id: Int64(Date().timeIntervalSince1970 * 1000), progress: Int(engine.currentTime * 1000),
                                   mode: mode, fontSize: 25, color: color, content: text)
            rawDanmaku.append(item)
            rawDanmaku.sort { $0.progress < $1.progress }
            rebuildLanes()
        } catch {
            danmakuToast = PlayerToastPolicy.buildQualityToastMessage(error.localizedDescription).message
        }
    }

    func toggleDanmaku() {        danmakuVisible.toggle()
        vault.danmakuEnabled = danmakuVisible
    }

    func selectSubtitle(_ track: SubtitleTrack?) async {
        selectedSubtitle = track
        localCues = []
        guard let track, let url = track.subtitleUrl else { subtitleEntries = []; return }
        subtitleEntries = (try? await api.fetchSubtitle(urlString: url)) ?? []
    }

    func importLocalSubtitle(url: URL) {
        guard let text = try? String(contentsOf: url, encoding: .utf8) else { return }
        selectedSubtitle = nil
        subtitleEntries = []
        localCues = SubtitleParser.parse(text)
    }

    func currentSubtitleText(at time: TimeInterval) -> String? {
        if let cue = localCues.first(where: { $0.contains(time) }) { return cue.text }
        if let cue = subtitleEntries.first(where: { ($0.from ?? 0) <= time && time <= ($0.to ?? 0) }) { return cue.content }
        return nil
    }

    private static func preferredStreamURL(_ stream: DASHStream) -> String? {
        if CdnPreferenceStore.shared.useBackup, let backup = stream.backupUrl?.first, !backup.isEmpty {
            return backup
        }
        return stream.baseUrl
    }

    static func pickStreams(from source: PlaybackSource) -> (String, String?)? {
        if let dash = source.dash {
            let videoCandidates = (dash.video ?? []).filter { stream in
                guard let url = preferredStreamURL(stream), !url.isEmpty, let codecs = stream.codecs?.lowercased() else { return false }
                return !codecs.hasPrefix("av01") && !codecs.hasPrefix("av1")
            }.sorted { ($0.bandwidth?.value ?? 0) > ($1.bandwidth?.value ?? 0) }
            guard let firstVideo = videoCandidates.first, let v = preferredStreamURL(firstVideo) else { return nil }
            let audio = (dash.audio ?? []).filter { preferredStreamURL($0) != nil }
                .sorted { ($0.bandwidth?.value ?? 0) > ($1.bandwidth?.value ?? 0) }
                .first.flatMap(preferredStreamURL)
            return (v, audio)
        }
        if let single = source.durl?.first?.url, !single.isEmpty {
            return (single, nil)
        }
        return nil
    }
}