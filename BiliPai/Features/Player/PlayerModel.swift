import Foundation

@MainActor
final class PlayerModel: ObservableObject {
    @Published private(set) var loading = true
    @Published private(set) var errorMessage: String?
    @Published private(set) var quality = 80
    @Published private(set) var currentQuality = 0
    @Published private(set) var lanes: [DanmakuLane] = []
    @Published var danmakuVisible = true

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

    private func rebuildLanes() {
        guard !rawDanmaku.isEmpty else { return }
        lanes = DanmakuScheduler.build(rawDanmaku, width: canvasWidth)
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