import AVFoundation
import AVKit
import SwiftUI

/// DASH 音视频双流同步播放引擎；单流 durl 时自动退化为单播放器
@MainActor
final class DualStreamEngine: ObservableObject {
    @Published private(set) var isPlaying = false
    @Published private(set) var currentTime: TimeInterval = 0
    @Published private(set) var duration: TimeInterval = 0
    @Published private(set) var isLoading = true
    @Published private(set) var isWeakNetwork = false
    @Published var volume: Float = 1.0 { didSet { audioPlayer?.volume = volume } }
    var videoGravity: AVLayerVideoGravity = .resizeAspect {
        didSet { playerLayer.videoGravity = videoGravity }
    }

    let playerLayer = AVPlayerLayer()
    private var videoPlayer: AVPlayer?
    private var audioPlayer: AVPlayer?
    private var timeObserver: Any?
    private var endObserver: NSObjectProtocol?
    private var stallObserver: NSObjectProtocol?

    init() {
        playerLayer.videoGravity = .resizeAspect
        playerLayer.backgroundColor = UIColor.black.cgColor
    }

    func load(videoURL: String, audioURL: String?, mixWithOthers: Bool = false) async throws {
        guard let vURL = URL(string: videoURL) else { throw BiliError.transport("视频地址无效") }
        cleanup()
        isLoading = true
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .moviePlayback, options: mixWithOthers ? [.mixWithOthers] : [])
        try? AVAudioSession.sharedInstance().setActive(true)
        let resilient = UserDefaults.standard.object(forKey: "bilipai.playback.resilientBuffer") as? Bool ?? true
        let v = AVPlayer(url: vURL)
        v.isMuted = true
        v.automaticallyWaitsToMinimizeStalling = true
        if resilient { v.currentItem?.preferredForwardBufferDuration = 5 }
        let a: AVPlayer?
        if let audioURL, let aURL = URL(string: audioURL) {
            let player = AVPlayer(url: aURL)
            player.volume = volume
            player.automaticallyWaitsToMinimizeStalling = true
            if resilient { player.currentItem?.preferredForwardBufferDuration = 5 }
            a = player
        } else {
            a = nil
            v.isMuted = false
        }
        videoPlayer = v
        audioPlayer = a
        playerLayer.player = v
        attachObservers(v, a)
        isLoading = false
    }

    func play() {
        videoPlayer?.play()
        audioPlayer?.play()
        isPlaying = true
    }

    func pause() {
        videoPlayer?.pause()
        audioPlayer?.pause()
        isPlaying = false
    }

    func toggle() { isPlaying ? pause() : play() }

    func seek(to seconds: TimeInterval) {
        let t = CMTime(seconds: max(0, seconds), preferredTimescale: 600)
        videoPlayer?.seek(to: t, toleranceBefore: .zero, toleranceAfter: .zero)
        audioPlayer?.seek(to: t, toleranceBefore: .zero, toleranceAfter: .zero)
        currentTime = t.seconds
    }

    func setRate(_ rate: Float) {
        videoPlayer?.rate = rate
        audioPlayer?.rate = rate
    }

    func unload() {
        cleanup()
        isPlaying = false
        isLoading = true
        currentTime = 0
        duration = 0
    }

    private func attachObservers(_ v: AVPlayer, _ a: AVPlayer?) {
        timeObserver = v.addPeriodicTimeObserver(
            forInterval: CMTime(seconds: 0.05, preferredTimescale: 600),
            queue: .main
        ) { [weak self] time in
            Task { @MainActor in
                guard let self, self.videoPlayer === v else { return }
                self.currentTime = time.seconds
                if let d = v.currentItem?.duration.seconds, d.isFinite, d > 0 { self.duration = d }
                if self.isWeakNetwork, v.rate > 0 { self.isWeakNetwork = false }
                if let a, v.rate > 0 {
                    let drift = abs(a.currentTime().seconds - time.seconds)
                    if drift > 0.3 { a.seek(to: time, toleranceBefore: .zero, toleranceAfter: .zero) }
                }
            }
        }
        if let item = v.currentItem {
            endObserver = NotificationCenter.default.addObserver(
                forName: .AVPlayerItemDidPlayToEndTime,
                object: item,
                queue: .main
            ) { [weak self] _ in
                Task { @MainActor in self?.isPlaying = false }
            }
            stallObserver = NotificationCenter.default.addObserver(
                forName: .AVPlayerItemPlaybackStalled,
                object: item,
                queue: .main
            ) { [weak self] _ in
                Task { @MainActor in self?.isWeakNetwork = true }
            }
        }
    }

    func dismissWeakNetworkHint() { isWeakNetwork = false }

    private func cleanup() {
        if let timeObserver, let v = videoPlayer { v.removeTimeObserver(timeObserver) }
        timeObserver = nil
        if let endObserver { NotificationCenter.default.removeObserver(endObserver) }
        endObserver = nil
        if let stallObserver { NotificationCenter.default.removeObserver(stallObserver) }
        stallObserver = nil
        isWeakNetwork = false
        videoPlayer?.pause()
        audioPlayer?.pause()
        videoPlayer = nil
        audioPlayer = nil
        playerLayer.player = nil
    }
}

struct VideoLayerView: UIViewRepresentable {
    let engine: DualStreamEngine
    var onReady: ((AVPlayerLayer) -> Void)? = nil
    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.backgroundColor = .black
        MainActor.assumeIsolated {
            view.layer.addSublayer(engine.playerLayer)
            onReady?(engine.playerLayer)
        }
        return view
    }
    func updateUIView(_ uiView: UIView, context: Context) {
        MainActor.assumeIsolated {
            engine.playerLayer.frame = uiView.bounds
            engine.playerLayer.videoGravity = engine.videoGravity
        }
    }
}

struct AirPlayRoutePicker: UIViewRepresentable {
    func makeUIView(context: Context) -> AVRoutePickerView {
        let view = AVRoutePickerView()
        view.tintColor = .white
        view.activeTintColor = UIColor(red: 0.984, green: 0.447, blue: 0.600, alpha: 1)
        return view
    }
    func updateUIView(_ uiView: AVRoutePickerView, context: Context) {}
}