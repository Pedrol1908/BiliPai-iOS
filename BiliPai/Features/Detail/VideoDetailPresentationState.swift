import Foundation

/// 上游 VideoDetailPresentationState.kt 的 Swift 对照：详情页返回相位、内容初始页解析与视频/分P/页签/全屏/PiP/导航标志状态。
enum VideoDetailReturnPhase: Equatable {
    case idle, previewing, committed
}

func resolveVideoContentInitialPage(selectedTabIndex: Int, pageCount: Int = 2) -> Int {
    if pageCount <= 0 { return 0 }
    return min(max(selectedTabIndex, 0), pageCount - 1)
}

final class VideoDetailPresentationState {
    var currentBvid: String
    var currentCid: Int64
    var selectedTabIndex: Int
    var portraitFullscreen: Bool
    var pipMode: Bool
    var navigatingToVideo: Bool = false
    var navigatingToAudioMode: Bool = false
    var navigatingToMiniMode: Bool = false
    var returnPhase: VideoDetailReturnPhase = .idle

    init(initialBvid: String, initialCid: Int64, initialSelectedTabIndex: Int, initialPortraitFullscreen: Bool, initialPipMode: Bool) {
        self.currentBvid = initialBvid
        self.currentCid = initialCid
        self.selectedTabIndex = initialSelectedTabIndex
        self.portraitFullscreen = initialPortraitFullscreen
        self.pipMode = initialPipMode
    }

    static func create(initialBvid: String, initialCid: Int64, initialPortraitFullscreen: Bool, initialPipMode: Bool) -> VideoDetailPresentationState {
        VideoDetailPresentationState(initialBvid: initialBvid, initialCid: initialCid, initialSelectedTabIndex: 0, initialPortraitFullscreen: initialPortraitFullscreen, initialPipMode: initialPipMode)
    }

    func switchVideo(bvid: String, cid: Int64) {
        currentBvid = bvid
        currentCid = cid
        selectedTabIndex = 0
    }

    func syncPlaybackIdentity(bvid: String, cid: Int64) {
        currentBvid = bvid
        currentCid = cid
    }

    func selectTab(index: Int) { selectedTabIndex = index }
    func setPortraitFullscreen(enabled: Bool) { portraitFullscreen = enabled }
    func syncPipMode(enabled: Bool) { pipMode = enabled }
    func markNavigatingToVideo() { navigatingToVideo = true }
    func clearNavigatingToVideo() { navigatingToVideo = false }
    func markNavigatingToAudioMode() { navigatingToAudioMode = true }
    func clearNavigatingToAudioMode() { navigatingToAudioMode = false }
    func markNavigatingToMiniMode() { navigatingToMiniMode = true }
    func updateReturnPhase(phase: VideoDetailReturnPhase) { returnPhase = phase }

    /// 对应上游 listSaver 的保存顺序：[bvid, cid, selectedTabIndex, portraitFullscreen]。
    func snapshotForRestore() -> [Any] {
        [currentBvid, currentCid, selectedTabIndex, portraitFullscreen]
    }

    static func restore(from values: [Any]) -> VideoDetailPresentationState? {
        guard values.count >= 4, let bvid = values[0] as? String, let cid = values[1] as? Int64, let tab = values[2] as? Int, let portrait = values[3] as? Bool else { return nil }
        return VideoDetailPresentationState(initialBvid: bvid, initialCid: cid, initialSelectedTabIndex: tab, initialPortraitFullscreen: portrait, initialPipMode: false)
    }
}