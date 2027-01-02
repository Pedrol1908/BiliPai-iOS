import Foundation

/// 上游 video/ui/components/DanmakuSettingsPanel.kt 的 Swift 对照：弹幕设置面板（面板锚点 Center/End/Bottom；面板表面 17 色：panel/item/title/supporting/divider/徽标背景边框内容/滑条激活与非激活轨道与刻度与滑块/重置按钮前景背景/输入框边框与背景，按 surface 亮度判定深色并分别取不同 alpha；弹幕屏蔽管理分区为关键词/正则/用户哈希三段，持久化为换行合并；屏蔽规则计数与徽标文案（<=0 显示 0、>99 显示 99+）、页签标签带计数；呈现方式 CenteredDialog 与 BottomSheet；布局策略按横屏宽>高判定：横屏最大宽取 min(380, 屏宽/2) 居中 End 锚点、竖屏取 min(400, 屏宽) 底部弹层 Bottom 锚点，横竖边距均 12dp、最小宽 0、最小高钳制 1，最大高横屏屏高减 24、竖屏取屏高 0.7 并四舍五入；背板拖拽位移不超过触摸阈值即关闭；九种滑条参数与预览应用）。
enum DanmakuSettingsPanelSpecAnchor: String {
    case center = "Center"
    case end = "End"
    case bottom = "Bottom"
}

struct DanmakuSettingsPanelSpecSurfaceColors: Equatable {
    var panelColor: UInt32
    var itemColor: UInt32
    var titleColor: UInt32
    var supportingColor: UInt32
    var dividerColor: UInt32
    var badgeBackgroundColor: UInt32
    var badgeBorderColor: UInt32
    var badgeContentColor: UInt32
    var sliderActiveTrackColor: UInt32
    var sliderInactiveTrackColor: UInt32
    var sliderActiveTickColor: UInt32
    var sliderInactiveTickColor: UInt32
    var sliderThumbColor: UInt32
    var resetButtonColor: UInt32
    var resetButtonBackgroundColor: UInt32
    var fieldBorderColor: UInt32
    var fieldBackgroundColor: UInt32
}

let DANMAKU_SETTINGS_PANEL_SPEC_SURFACE_COLOR_COUNT = 17

func resolveDanmakuSettingsPanelSpecSupportingAlpha(isDark: Bool) -> Double {
    isDark ? 0.78 : 0.72
}

func resolveDanmakuSettingsPanelSpecBadgeBackgroundAlpha(isDark: Bool) -> Double {
    isDark ? 0.55 : 0.85
}

func resolveDanmakuSettingsPanelSpecBadgeBorderAlpha(isDark: Bool) -> Double {
    isDark ? 0.45 : 0.28
}

func resolveDanmakuSettingsPanelSpecDividerAlpha(isDark: Bool) -> Double {
    isDark ? 0.55 : 0.7
}

func resolveDanmakuSettingsPanelSpecInactiveTrackAlpha(isDark: Bool) -> Double {
    isDark ? 0.85 : 1.0
}

func resolveDanmakuSettingsPanelSpecActiveTickAlpha() -> Double { 0.4 }

func resolveDanmakuSettingsPanelSpecInactiveTickAlpha(isDark: Bool) -> Double {
    isDark ? 0.18 : 0.12
}

func resolveDanmakuSettingsPanelSpecResetButtonBackgroundAlpha(isDark: Bool) -> Double {
    isDark ? 0.55 : 0.7
}

func resolveDanmakuSettingsPanelSpecFieldBorderAlpha(isDark: Bool) -> Double {
    isDark ? 0.45 : 0.35
}

func resolveDanmakuSettingsPanelSpecFieldBackgroundAlpha(isDark: Bool) -> Double {
    isDark ? 0.45 : 1.0
}

func resolveDanmakuSettingsPanelSpecItemColorChoice(isDark: Bool) -> String {
    isDark ? "surfaceContainer" : "surfaceContainerLowest"
}

enum DanmakuSettingsPanelSpecPresentation: String {
    case centeredDialog = "CenteredDialog"
    case bottomSheet = "BottomSheet"
}

struct DanmakuSettingsPanelSpecLayoutPolicy: Equatable {
    let presentation: DanmakuSettingsPanelSpecPresentation
    let anchor: DanmakuSettingsPanelSpecAnchor
    let horizontalPaddingDp: Float
    let bottomPaddingDp: Float
    let minWidthDp: Float
    let maxWidthDp: Float
    let maxHeightDp: Float
}

func resolveDanmakuSettingsPanelSpecLayoutPolicy(isFullscreen: Bool, screenWidthDp: Float, screenHeightDp: Float, fullscreenWidthMode: String = "THIRD") -> DanmakuSettingsPanelSpecLayoutPolicy {
    let width = max(Float(0), screenWidthDp)
    let height = max(Float(0), screenHeightDp)
    let landscape = width > height
    let resolvedWidth = landscape ? min(Float(380), width / 2) : min(Float(400), width)
    let maxHeight = landscape ? max(Float(1), height - 24) : max(Float(1), (height * 0.7).rounded())
    return DanmakuSettingsPanelSpecLayoutPolicy(presentation: landscape ? .centeredDialog : .bottomSheet, anchor: landscape ? .end : .bottom, horizontalPaddingDp: 12, bottomPaddingDp: 12, minWidthDp: 0, maxWidthDp: max(Float(1), resolvedWidth), maxHeightDp: maxHeight)
}

func shouldDismissDanmakuSettingsPanelSpecFromBackdropGesture(maxDragDistancePx: Float, touchSlopPx: Float) -> Bool {
    maxDragDistancePx <= touchSlopPx
}

enum DanmakuSettingsPanelSpecBlockRuleSection: String {
    case keyword = "KEYWORD"
    case regex = "REGEX"
    case userHash = "USER_HASH"
}

func resolveDanmakuSettingsPanelSpecBlockRuleSections(raw: String) -> [DanmakuSettingsPanelSpecBlockRuleSection: [String]] {
    var result: [DanmakuSettingsPanelSpecBlockRuleSection: [String]] = [:]
    for line in raw.split(whereSeparator: { $0 == "\n" || $0 == "\r" }) {
        let token = line.trimmingCharacters(in: .whitespaces)
        guard !token.isEmpty else { continue }
        if token.hasPrefix("re:") { result[.regex, default: []].append(String(token.dropFirst(3))) }
        else if token.hasPrefix("uid:") { result[.userHash, default: []].append(String(token.dropFirst(4))) }
        else { result[.keyword, default: []].append(token) }
    }
    return result
}

func resolveDanmakuSettingsPanelSpecBlockRuleCount(keyword: [String], regex: [String], userHash: [String]) -> Int {
    keyword.count + regex.count + userHash.count
}

func resolveDanmakuSettingsPanelSpecBlockRuleBadgeText(count: Int) -> String {
    if count <= 0 { return "0" }
    if count > 99 { return "99+" }
    return String(count)
}

func resolveDanmakuSettingsPanelSpecBlockManagerTabLabel(label: String, count: Int) -> String {
    count > 0 ? label + " " + String(count) : label
}

enum DanmakuSettingsPanelSpecSliderParameter: String, CaseIterable {
    case opacity = "OPACITY"
    case fontScale = "FONT_SCALE"
    case fontWeight = "FONT_WEIGHT"
    case speed = "SPEED"
    case displayArea = "DISPLAY_AREA"
    case strokeWidth = "STROKE_WIDTH"
    case lineHeight = "LINE_HEIGHT"
    case scrollDuration = "SCROLL_DURATION"
    case staticDuration = "STATIC_DURATION"
}

func resolveDanmakuSettingsPanelSpecSliderPreviewValue(parameter: DanmakuSettingsPanelSpecSliderParameter, rawValue: Float) -> Float {
    switch parameter {
    case .fontWeight: return (rawValue.rounded()).clamped(to: 100...900)
    case .opacity: return rawValue.clamped(to: 0...1)
    case .fontScale: return rawValue.clamped(to: 0.5...2.0)
    case .speed, .displayArea, .strokeWidth, .lineHeight, .scrollDuration, .staticDuration: return max(0, rawValue)
    }
}

extension Float {
    fileprivate func clamped(to range: ClosedRange<Float>) -> Float {
        min(max(self, range.lowerBound), range.upperBound)
    }
}