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
    @Published var resumeNotice: String?
    private var ticker: Timer?
    private var sleepDeadline: Date?
    private var progressKey: String?
    private var lastSavedProgress: TimeInterval = 0
    private let api: BiliAPI
    private let vault: CredentialVault
    @Published var queue: [FeedItem]
    @Published var index = 0

    /// 渐弱淡出参数（对齐上游 SleepTimerFadePolicy：默认 12 秒，范围 3–120 秒，感知平方余弦曲线）
    static let fadePresets = [5, 12, 20, 30]

    init(api: BiliAPI, vault: CredentialVault, queue: [FeedItem]) {
        self.api = api
        self.vault = vault
        self.queue = queue
    }

    static func fadeVolumeFactor(elapsed: TimeInterval, total: TimeInterval) -> Float {
        guard total > 0 else { return 0 }
        let progress = min(max(elapsed / total, 0), 1)
        let cosine = 0.5 * (1 + cos(Double.pi * progress))
        return Float(min(max(cosine * cosine, 0), 1))
    }

    /// 倒计时最后阶段的淡出窗口：剩余不足配置时长时按剩余时间等比缩放，关闭淡出返回 0
    static func fadeWindow(remaining: TimeInterval, enabled: Bool, configured: Int) -> TimeInterval {
        guard enabled, remaining > 0 else { return 0 }
        let seconds = min(max(configured, 3), 120)
        return min(remaining, TimeInterval(seconds))
    }

    var current: FeedItem? { queue.indices.contains(index) ? queue[index] : nil }

    func loadCurrent() async {
        guard let item = current, let bvid = item.bvid else { return }
        saveCurrentProgress()
        player?.pause()
        errorMessage = nil
        resumeNotice = nil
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
            progressKey = PlaybackProgressStore.key(bvid: bvid, cid: playCID)
            lastSavedProgress = 0
            p.play()
            isPlaying = true
            if vault.listenAutoResume, let key = progressKey {
                let saved = PlaybackProgressStore.shared.progress(for: key)
                if saved > 5 {
                    p.seek(to: CMTime(seconds: saved, preferredTimescale: 600), toleranceBefore: .zero, toleranceAfter: .zero) { _ in }
                    elapsed = saved
                    lastSavedProgress = saved
                    resumeNotice = "已从上次位置 \(Int(saved))s 继续播放"
                }
            }
            startTicker(title: item.title ?? "", artist: item.owner?.name ?? "")
            if !IncognitoSettings.shared.enabled {
                ListenHistoryStore.shared.record(bvid: bvid, title: item.title ?? "", artist: item.owner?.name ?? "", cover: item.pic)
            }
            // 在线歌词源：优先使用视频 CC 字幕轨（B 站音乐类视频的歌词通常以字幕形式提供）
            lyrics = []
            if let tracks = try? await api.subtitleTracks(bvid: bvid, cid: playCID),
               let track = tracks.first(where: { ($0.lan ?? "").hasPrefix("zh") }) ?? tracks.first,
               let urlString = track.subtitleUrl,
               let entries = try? await api.fetchSubtitle(urlString: urlString) {
                lyrics = entries.compactMap { entry in
                    guard let from = entry.from, let content = entry.content, !content.isEmpty else { return nil }
                    return LyricLine(time: from, text: content, translation: nil)
                }
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// 从播放历史重新播放（适配上游 PlayHistorySheet 点击历史项）
    func playEntry(_ entry: ListenHistoryEntry) {
        guard let bvid = entry.bvid, !bvid.isEmpty else { return }
        let item = FeedItem(
            bvid: bvid, aid: nil, cid: nil, title: entry.title, pic: entry.cover,
            desc: nil, duration: nil, pubdate: nil,
            owner: Owner(mid: nil, name: entry.artist, face: nil), stat: nil
        )
        saveCurrentProgress()
        queue = [item]
        index = 0
        Task { await loadCurrent() }
    }

    /// 音乐区排行榜（rid=3）作为听视频队列
    func loadMusicRanking() async {
        do {
            let items = try await api.ranking(rid: 3)
            guard !items.isEmpty else { errorMessage = "音乐排行暂时为空"; return }
            queue = items
            index = 0
            await loadCurrent()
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
        saveCurrentProgress()
        index += 1
        Task { await loadCurrent() }
    }

    func previous() {
        guard index > 0 else { return }
        saveCurrentProgress()
        index -= 1
        Task { await loadCurrent() }
    }

    func setSleep(_ minutes: Int) {
        sleepMinutes = minutes
        sleepDeadline = minutes > 0 ? Date().addingTimeInterval(TimeInterval(minutes * 60)) : nil
        player?.volume = 1.0
    }

    func stop() {
        saveCurrentProgress()
        ticker?.invalidate()
        player?.pause()
        player?.volume = 1.0
        player = nil
        isPlaying = false
        sleepDeadline = nil
    }

    private func saveCurrentProgress() {
        guard !IncognitoSettings.shared.enabled else { return }
        guard let p = player, let key = progressKey else { return }
        let t = p.currentTime().seconds
        guard t.isFinite, t > 5 else { return }
        PlaybackProgressStore.shared.save(t, for: key)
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
                if self.elapsed > 5, abs(self.elapsed - self.lastSavedProgress) >= 5 {
                    self.lastSavedProgress = self.elapsed
                    self.saveCurrentProgress()
                }
                if let deadline = self.sleepDeadline {
                    let remaining = deadline.timeIntervalSinceNow
                    if remaining <= 0 {
                        self.stop()
                        self.sleepMinutes = 0
                    } else {
                        let window = Self.fadeWindow(remaining: remaining, enabled: self.vault.sleepFadeEnabled, configured: self.vault.sleepFadeDuration)
                        if window > 0 {
                            self.player?.volume = Self.fadeVolumeFactor(elapsed: window - remaining, total: window)
                        } else {
                            self.player?.volume = 1.0
                        }
                    }
                }
            }
        }
    }
}