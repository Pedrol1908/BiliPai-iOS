import Foundation

@MainActor
final class PlayerModel: ObservableObject {
    @Published private(set) var loading = true
    @Published private(set) var errorMessage: String?
    @Published private(set) var quality = 80
    @Published private(set) var currentQuality = 0
    @Published private(set) var lanes: [DanmakuLane] = []
    @Published var danmakuVisible = true
    @Published private(set) var subtitleTracks: [SubtitleTrack] = []
    @Published var selectedSubtitle: SubtitleTrack?
    @Published private(set) var subtitleEntries: [SubtitleEntry] = []
    @Published private(set) var localCues: [LocalSubtitleCue] = []

    private let api: BiliAPI
    private let engine: DualStreamEngine
    private let vault: CredentialVault
    private let bvid: String
    private let cid: Int
    private let aid: Int
    private var canvasWidth: CGFloat = 390
    private var rawDanmaku: [DanmakuItem] = []

    init(api: BiliAPI, engine: DualStreamEngine, vault: CredentialVault, bvid: String, cid: Int, aid: Int) {
        self.api = api
        self.engine = engine
        self.vault = vault
        self.bvid = bvid
        self.cid = cid
        self.aid = aid
        self.quality = vault.preferredQuality
        self.danmakuVisible = vault.danmakuEnabled
    }

    func setCanvasWidth(_ width: CGFloat) {
        guard abs(width - canvasWidth) > 1 else { return }
        canvasWidth = width
        rebuildLanes()
    }

    func load() async {
        loading = true
        errorMessage = nil
        do {
            let source = try await api.playback(bvid: bvid, cid: cid, quality: quality)
            currentQuality = source.quality?.value ?? quality
            guard let (video, audio) = Self.pickStreams(from: source) else {
                throw BiliError.decoding("没有可用的播放流")
            }
            try await engine.load(videoURL: video, audioURL: audio)
            engine.play()
            rawDanmaku = await api.danmakuAll(cid: cid, aid: aid)
            lanes = DanmakuScheduler.build(rawDanmaku, width: canvasWidth)
            subtitleTracks = (try? await api.subtitleTracks(bvid: bvid, cid: cid)) ?? []
        } catch {
            errorMessage = error.localizedDescription
        }
        loading = false
    }

    func switchQuality(_ qn: Int) async {
        guard qn != quality else { return }
        quality = qn
        vault.preferredQuality = qn
        await load()
    }

    func toggleDanmaku() {
        danmakuVisible.toggle()
        vault.danmakuEnabled = danmakuVisible
    }

    func setCanvasWidth(_ width: CGFloat) {
        guard abs(width - canvasWidth) > 1 else { return }
        canvasWidth = width
        guard !rawDanmaku.isEmpty else { return }
        lanes = DanmakuScheduler.build(rawDanmaku, width: canvasWidth)
    }

    func selectSubtitle(_ track: SubtitleTrack?) async {
        selectedSubtitle = track
        localCues = []
        guard let track, let url = track.subtitle_url else { subtitleEntries = []; return }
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
        if let cue = subtitleEntries.first(where: { (cue.from ?? 0) <= time && time <= (cue.to ?? 0) }) { return cue.content }
        return nil
    }

    static func pickStreams(from source: PlaybackSource) -> (String, String?)? {
        if let dash = source.dash {
            let videoCandidates = (dash.video ?? []).filter { stream in
                guard let url = stream.baseUrl, !url.isEmpty, let codecs = stream.codecs?.lowercased() else { return false }
                return !codecs.hasPrefix("av01") && !codecs.hasPrefix("av1")
            }.sorted { ($0.bandwidth?.value ?? 0) > ($1.bandwidth?.value ?? 0) }
            guard let v = videoCandidates.first?.baseUrl else { return nil }
            let audio = (dash.audio ?? []).filter { $0.baseUrl != nil }
                .sorted { ($0.bandwidth?.value ?? 0) > ($1.bandwidth?.value ?? 0) }
                .first?.baseUrl
            return (v, audio)
        }
        if let single = source.durl?.first?.url, !single.isEmpty {
            return (single, nil)
        }
        return nil
    }
}