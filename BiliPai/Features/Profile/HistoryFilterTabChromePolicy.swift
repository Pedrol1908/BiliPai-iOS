import Foundation

/// 上游 HistoryFilterTabChromePolicy.kt 的 Swift 对照：历史筛选标签液态 Dock 与原生 chip 尺寸规格。
struct HistoryFilterTabChromeSpec: Equatable {
    let useLiquidDock: Bool
    let heightDp: Int
    let indicatorHeightDp: Int
    let itemWidthDp: Int?
    let horizontalPaddingDp: Int
    let labelFontSizeSp: Int
    let dragSelectionEnabled: Bool
}

enum HistoryFilterTabChromePolicy {
    static let liquidDockLabelFontSizeSp = 15

    static func shouldUseHistoryFilterLiquidDock(androidNativeLiquidGlassEnabled: Bool) -> Bool { androidNativeLiquidGlassEnabled }

    static func resolveHistoryFilterTabItemWidthDp(filterCount: Int) -> Int {
        if filterCount >= 5 { return 56 }
        if filterCount >= 4 { return 60 }
        return 66
    }

    static func resolveSpec(otherGlassEnabled: Bool, compactChipHeightDp: Int, topHorizontalPaddingDp: Int, filterCount: Int = HistoryContentFilter.allCases.count) -> HistoryFilterTabChromeSpec {
        let useLiquidDock = shouldUseHistoryFilterLiquidDock(androidNativeLiquidGlassEnabled: otherGlassEnabled)
        if useLiquidDock {
            let sharedDockHeightDp = 56
            return HistoryFilterTabChromeSpec(useLiquidDock: true, heightDp: sharedDockHeightDp, indicatorHeightDp: max(Int((Float(sharedDockHeightDp) * 0.8).rounded()), 1), itemWidthDp: nil, horizontalPaddingDp: topHorizontalPaddingDp, labelFontSizeSp: liquidDockLabelFontSizeSp, dragSelectionEnabled: true)
        }
        return HistoryFilterTabChromeSpec(useLiquidDock: false, heightDp: compactChipHeightDp, indicatorHeightDp: 30, itemWidthDp: resolveHistoryFilterTabItemWidthDp(filterCount: filterCount), horizontalPaddingDp: 12, labelFontSizeSp: liquidDockLabelFontSizeSp, dragSelectionEnabled: false)
    }
}