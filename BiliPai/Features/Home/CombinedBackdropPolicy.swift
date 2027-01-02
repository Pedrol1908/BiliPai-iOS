import Foundation

/// 上游 home/components/liquid/CombinedBackdrop.kt 的 Swift 对照：页面 backdrop 先采样、着色 Tab 捕获后采样，作为液态指示器单一采样源。
struct CombinedBackdropSpec: Equatable {
    var firstCoordinatesDependent: Bool
    var secondCoordinatesDependent: Bool
    var includeFirst: Bool = true
    var wrapsFirstAsContinuous: Bool = true
    var wrapsSecondAsContinuous: Bool = true
}

func resolveCombinedBackdropCoordinatesDependent(first: Bool, second: Bool) -> Bool { first || second }

/// 每个源使用相同连续采样，不重复包裹已是 ContinuousBackdrop 的源。
func resolveCombinedBackdropSpec(firstIsContinuous: Bool, secondIsContinuous: Bool, includeFirst: Bool = true) -> CombinedBackdropSpec {
    CombinedBackdropSpec(firstCoordinatesDependent: false, secondCoordinatesDependent: false, includeFirst: includeFirst, wrapsFirstAsContinuous: !firstIsContinuous, wrapsSecondAsContinuous: !secondIsContinuous)
}

func shouldDrawCombinedBackdropFirst(includeFirst: Bool) -> Bool { includeFirst }
func shouldAlwaysDrawCombinedBackdropSecond() -> Bool { true }