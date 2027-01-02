import Foundation

/// 上游 video/ui/overlay/ImmersiveStatusBarBackdrop.kt 的 Swift 对照：沉浸式状态栏背景（帧模糊、高度与裁切、低系统版本降级、无帧时回退纯色）。
struct ImmersiveStatusBarBackdropSpec: Equatable {
    var visible: Bool
    var heightDp: Float
    var blurRadiusDp: Float
    var blurSupported: Bool
    var clipsToBounds: Bool = true
    var usesSolidFallback: Bool
}

func resolveImmersiveStatusBarBackdropSpec(hasAmbientFrame: Bool, heightDp: Float, sdkInt: Int) -> ImmersiveStatusBarBackdropSpec {
    let blur = sdkInt >= 31
    return ImmersiveStatusBarBackdropSpec(visible: heightDp > 0, heightDp: max(heightDp, 0), blurRadiusDp: blur ? 24 : 0, blurSupported: blur, usesSolidFallback: !hasAmbientFrame || !blur)
}

func shouldFreezeImmersiveBackdropFrameWhileScrolling(isScrolling: Bool) -> Bool { isScrolling }