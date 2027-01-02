import Foundation

/// 上游 video/ui/components/DanmakuSettingsSlider.kt 的 Swift 对照：弹幕参数滑杆（标题/当前值/恢复同排；拖动预览与松手保存独立；可选销毁时提交）。
struct DanmakuSettingsSliderSpec: Equatable {
    var label: String
    var value: Float
    var minValue: Float
    var maxValue: Float
    var steps: Int
    var defaultValue: Float?
    var showsResetButton: Bool
    var commitOnDispose: Bool
}

func resolveDanmakuSettingsSliderSpec(label: String, value: Float, range: ClosedRange<Float>, steps: Int, defaultValue: Float?, commitOnDispose: Bool = false) -> DanmakuSettingsSliderSpec {
    let clamped = min(max(value, range.lowerBound), range.upperBound)
    let showsReset: Bool
    if let defaultValue = defaultValue { showsReset = abs(defaultValue - clamped) > 0.0001 } else { showsReset = false }
    return DanmakuSettingsSliderSpec(label: label, value: clamped, minValue: range.lowerBound, maxValue: range.upperBound, steps: max(steps, 0), defaultValue: defaultValue, showsResetButton: showsReset, commitOnDispose: commitOnDispose)
}

func shouldPreviewDanmakuSliderWhileDragging() -> Bool { true }
func shouldPersistDanmakuSliderOnlyOnRelease() -> Bool { true }
func resolveDanmakuSliderResetValue(_ spec: DanmakuSettingsSliderSpec) -> Float { spec.defaultValue ?? spec.value }