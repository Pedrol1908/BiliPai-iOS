import Foundation

/// 上游 video/ui/components/CelebrationAnimations.kt 的 Swift 对照：点赞爆发等庆祝动画（可见 + 未降低动效 + 动画门控才播放；支持皮肤动态资源，皮肤不可用时回退默认图标）。
struct CelebrationAnimationSpec: Equatable {
    var visible: Bool
    var reducedMotion: Bool
    var animationGateActive: Bool
    var usesSkinAnimatedAsset: Bool
    var fallbackSystemIcon: Bool
    var playsOncePerVisibility: Bool = true
}

func resolveCelebrationAnimationSpec(visible: Bool, reducedMotion: Bool, animationGateActive: Bool, skinAnimatedAssetPath: String?) -> CelebrationAnimationSpec {
    let path = skinAnimatedAssetPath?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return CelebrationAnimationSpec(visible: visible, reducedMotion: reducedMotion, animationGateActive: animationGateActive, usesSkinAnimatedAsset: !path.isEmpty, fallbackSystemIcon: path.isEmpty)
}

func shouldPlayCelebrationAnimation(_ spec: CelebrationAnimationSpec) -> Bool {
    spec.visible && !spec.reducedMotion && spec.animationGateActive
}