import SwiftUI
import AVFoundation
import MediaPlayer

/// 锁屏 / 控制中心媒体信息与远程控制（适配上游 AudioNowPlayingSession / BackgroundAudioService）
@MainActor
final class NowPlayingController: ObservableObject {
    static let shared = NowPlayingController()
    var onToggle: (() -> Void)?
    var onNext: (() -> Void)?
    var onPrevious: (() -> Void)?
    private var registered = false

    func update(title: String, artist: String, duration: TimeInterval, rate: Float = 1) {
        MPNowPlayingInfoCenter.default().nowPlayingInfo = [
            MPMediaItemPropertyTitle: title,
            MPMediaItemPropertyArtist: artist,
            MPMediaItemPropertyPlaybackDuration: duration,
            MPNowPlayingInfoPropertyPlaybackRate: rate,
        ]
    }

    func register() {
        guard !registered else { return }
        registered = true
        let center = MPRemoteCommandCenter.shared()
        center.playCommand.addTarget { [weak self] _ in self?.onToggle?(); return .success }
        center.pauseCommand.addTarget { [weak self] _ in self?.onToggle?(); return .success }
        center.togglePlayPauseCommand.addTarget { [weak self] _ in self?.onToggle?(); return .success }
        center.nextTrackCommand.addTarget { [weak self] _ in self?.onNext?(); return .success }
        center.previousTrackCommand.addTarget { [weak self] _ in self?.onPrevious?(); return .success }
    }
}

@MainActor
final class ListenModeModel: ObservableObject {
    @Published private(set) var player: AVPlayer?
    @Published private(set) var isPlaying = false
    @Published private(set) var elapsed: TimeInterval = 0
    @Published private(set) var duration: TimeInterval = 0
    @Published private(set) var lyrics: [LyricLine] = []
    @Published var sleepMinutes = 0
    @Published var vinylMode = true
    @Published var errorMessage: String?
    private var ticker: Timer?
    private var sleepDeadline: Date?
    private let api: BiliAPI
    let queue: [FeedItem]
    @Published var index = 0

    init(api: BiliAPI, queue: [FeedItem]) {
        self.api = api
        self.queue = queue
    }

    var current: FeedItem? { queue.indices.contains(index) ? queue[index] : nil }

    func loadCurrent() async {
        guard let item = current, let bvid = item.bvid else { return }
        player?.pause()
        errorMessage = nil
        do {
            let cid = item.cid?.value ?? 0
            let info = try await api.detail(bvid: bvid)
            let playCID = cid > 0 ? cid : (info.cid?.value ?? 0)
            let source = try await api.playback(bvid: bvid, cid: playCID, quality: 32)
            guard let (video, audio) = PlayerModel.pickStreams(from: source), let url = URL(string: audio ?? video) else {
                errorMessage = "没有可用音频流"
                return
            }
            try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .moviePlayback)
            try? AVAudioSession.sharedInstance().setActive(true)
            let p = AVPlayer(url: url)
            player = p
            p.play()
            isPlaying = true
            startTicker(title: item.title ?? "", artist: item.owner?.name ?? "")
            if let lrcURL = Bundle.main.url(forResource: "demo", withExtension: "lrc") {
                lyrics = LyricsParser.parse((try? String(contentsOf: lrcURL)) ?? "")
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func importLyrics(url: URL) {
        guard let text = try? String(contentsOf: url, encoding: .utf8) else { return }
        lyrics = LyricsParser.parse(text)
    }

    func toggle() {
        if isPlaying { player?.pause() } else { player?.play() }
        isPlaying.toggle()
    }

    func next() {
        guard index + 1 < queue.count else { return }
        index += 1
        Task { await loadCurrent() }
    }

    func previous() {
        guard index > 0 else { return }
        index -= 1
        Task { await loadCurrent() }
    }

    func setSleep(_ minutes: Int) {
        sleepMinutes = minutes
        sleepDeadline = minutes > 0 ? Date().addingTimeInterval(TimeInterval(minutes * 60)) : nil
    }

    func stop() {
        ticker?.invalidate()
        player?.pause()
        player = nil
        isPlaying = false
    }

    private func startTicker(title: String, artist: String) {
        ticker?.invalidate()
        NowPlayingController.shared.register()
        NowPlayingController.shared.onToggle = { [weak self] in self?.toggle() }
        NowPlayingController.shared.onNext = { [weak self] in self?.next() }
        NowPlayingController.shared.onPrevious = { [weak self] in self?.previous() }
        NowPlayingController.shared.update(title: title, artist: artist, duration: 0)
        ticker = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self, let p = self.player else { return }
                self.elapsed = p.currentTime().seconds
                if let d = p.currentItem?.duration.seconds, d.isFinite { self.duration = d }
                if let deadline = self.sleepDeadline, Date() >= deadline { self.stop(); self.sleepMinutes = 0 }
            }
        }
    }
}