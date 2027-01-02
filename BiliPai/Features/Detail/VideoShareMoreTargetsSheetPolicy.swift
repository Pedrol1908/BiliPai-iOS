import Foundation

/// 上游 video/share/VideoShareMoreTargetsSheet.kt 的 Swift 对照：视频分享更多目标面板（枚举可分享应用、排除自身、按系统默认顺序、展示图标与名称、导航栏内边距）。
struct VideoShareTargetSpec: Equatable {
    var packageName: String
    var label: String
    var hasIcon: Bool = true
}

func resolveVideoShareMoreTargets(installed: [VideoShareTargetSpec], ownPackageName: String, maxCount: Int = 24) -> [VideoShareTargetSpec] {
    var seen = Set<String>()
    var result: [VideoShareTargetSpec] = []
    for target in installed where target.packageName != ownPackageName && !target.packageName.isEmpty {
        if seen.insert(target.packageName).inserted { result.append(target) }
        if result.count >= max(maxCount, 1) { break }
    }
    return result
}

func resolveVideoShareMoreTargetsEmptyState(_ targets: [VideoShareTargetSpec]) -> Bool { targets.isEmpty }
func shouldApplyNavigationBarPaddingToShareTargetsSheet() -> Bool { true }