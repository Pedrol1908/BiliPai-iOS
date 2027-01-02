import Foundation

/// 上游 video/ui/section/VideoPlayerSectionHosts.kt 的 Swift 对照：播放器宿主段（锁屏/画中画/弹幕输入激活时不分发键盘动作、快捷键覆盖优先于默认映射、销毁与首帧后浮层宿主门控）。
struct VideoPlayerKeyDispatchSpec: Equatable {
    var shouldDispatch: Bool
    var blockedReason: String?
    var resolvedAction: String?
}

func resolveVideoPlayerKeyDispatchSpec(actionName: String?, isScreenLocked: Bool, isInPipMode: Bool, isTextInputActive: Bool, overrideActionName: String? = nil) -> VideoPlayerKeyDispatchSpec {
    if isScreenLocked { return VideoPlayerKeyDispatchSpec(shouldDispatch: false, blockedReason: "SCREEN_LOCKED", resolvedAction: nil) }
    if isInPipMode { return VideoPlayerKeyDispatchSpec(shouldDispatch: false, blockedReason: "PIP", resolvedAction: nil) }
    if isTextInputActive { return VideoPlayerKeyDispatchSpec(shouldDispatch: false, blockedReason: "TEXT_INPUT", resolvedAction: nil) }
    let resolved = overrideActionName ?? actionName
    if let resolved = resolved, !resolved.isEmpty { return VideoPlayerKeyDispatchSpec(shouldDispatch: true, blockedReason: nil, resolvedAction: resolved) }
    return VideoPlayerKeyDispatchSpec(shouldDispatch: false, blockedReason: "NO_ACTION", resolvedAction: nil)
}

func resolveVideoPlayerSuccessPostOverlayVisibleSpec(showsSuccessState: Boolean, isScreenLocked: Boolean, isInPipMode: Boolean) -> Bool {
    showsSuccessState && !isScreenLocked && !isInPipMode
}