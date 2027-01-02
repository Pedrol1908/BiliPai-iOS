import Foundation

/// 上游 live/LiveHomeSelectableChip.kt 的 Swift 对照：直播首页分区 Chip（Miuix 非玻璃走筛选 Chip；原生 Material3 且未开液态玻璃走原生样式；其余走主题 Token）。
struct LiveHomeSelectableChipSpec: Equatable {
    var label: String
    var selected: Bool
    var compact: Bool
    var usesMiuixFilterChip: Bool
    var nativeMaterialStyle: Bool
    var miuixNavigationColors: Bool
}

func resolveLiveHomeSelectableChipSpec(label: String, selected: Bool, compact: Bool, miuixNonGlassEnabled: Bool, isMaterial3: Bool, liquidGlassEnabled: Bool) -> LiveHomeSelectableChipSpec {
    LiveHomeSelectableChipSpec(label: label, selected: selected, compact: compact, usesMiuixFilterChip: miuixNonGlassEnabled, nativeMaterialStyle: isMaterial3 && !liquidGlassEnabled, miuixNavigationColors: miuixNonGlassEnabled)
}

func shouldRenderLiveHomeChipWithMiuix(_ miuixNonGlassEnabled: Bool) -> Bool { miuixNonGlassEnabled }