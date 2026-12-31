import Foundation

/// 上游 video/screen/VideoDetailSkeletonHandoff.kt 的 Swift 对照：正文挂载许可与骨架保留判定（分栏独立交接）。
struct VideoDetailSkeletonHandoffState: Equatable {
    let identity: String
    let ready: Bool
    let loading: Bool
    let entryContentReady: Bool
    let revealProgress: Float
}

func shouldMountVideoDetailContent(ready: Bool, entryContentReady: Bool) -> Bool {
    ready && entryContentReady
}

func shouldRetainVideoDetailSkeleton(_ state: VideoDetailSkeletonHandoffState) -> Bool {
    state.loading || (state.ready && (!state.entryContentReady || state.revealProgress < 1.0))
}

func shouldRevealVideoDetailLateContent(seededReady: Bool, ready: Bool, entryContentReady: Bool) -> Bool {
    let mountContent = shouldMountVideoDetailContent(ready: ready, entryContentReady: entryContentReady)
    return mountContent || (seededReady && ready)
}