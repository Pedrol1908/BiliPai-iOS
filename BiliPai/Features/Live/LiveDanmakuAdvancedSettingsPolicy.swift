import Foundation

/// 上游 live/LiveDanmakuAdvancedSettings.kt 的 Swift 对照：直播弹幕高级设置（样式与字号预览/保存分离、文字色、大量模式、静态转滚动、固定速度）。
struct LiveDanmakuAdvancedSettingsSpec: Equatable {
    var styleOption: String
    var fontSizeScale: Float
    var textColor: UInt32
    var massiveMode: Bool
    var staticToScroll: Bool
    var fixedVelocity: Bool
    var showsPreview: Bool
    var sharesContentAcrossMaterials: Bool = true
}

func resolveLiveDanmakuAdvancedSettingsSpec(styleOption: String, fontSizeScale: Float, textColor: UInt32, massiveMode: Bool, staticToScroll: Bool, fixedVelocity: Bool) -> LiveDanmakuAdvancedSettingsSpec {
    LiveDanmakuAdvancedSettingsSpec(styleOption: styleOption, fontSizeScale: min(max(fontSizeScale, 0.5), 2), textColor: textColor, massiveMode: massiveMode, staticToScroll: staticToScroll, fixedVelocity: fixedVelocity, showsPreview: true)
}

func shouldPersistLiveDanmakuStyleOnlyOnRelease() -> Bool { true }
func shouldPreviewLiveDanmakuStyleWhileDragging() -> Bool { true }