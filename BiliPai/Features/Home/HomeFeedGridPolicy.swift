import Foundation

/// 上游 HomeFeedGridPolicy.kt 的 Swift 对照：首页网格列数/宽屏分档/固定列记忆与卡片比例。
enum WindowWidthSizeClass: Equatable {
    case compact, medium, expanded, large, extraLarge
}

struct HomeFeedCardWidthPreset: Equatable {
    var minCardWidthDp: Int?
    static let standard = HomeFeedCardWidthPreset(minCardWidthDp: nil)
}

enum HomeFeedGridPolicy {
    static let maxContentWidthDp: Float = 1280

    static func resolveWindowWidthSizeClass(_ widthDp: Float) -> WindowWidthSizeClass {
        if widthDp < 600 { return .compact }
        if widthDp < 840 { return .medium }
        if widthDp < 1200 { return .expanded }
        if widthDp < 1600 { return .large }
        return .extraLarge
    }

    private static func maxColumns(widthSizeClass: WindowWidthSizeClass, isSingleColumnMode: Bool) -> Int {
        if isSingleColumnMode { return 2 }
        switch widthSizeClass {
        case .compact: return 4
        case .medium: return 6
        case .expanded: return 6
        case .large: return 7
        case .extraLarge: return 8
        }
    }

    private static func resolveHomeFeedPinchColumnBounds(widthSizeClass: WindowWidthSizeClass, contentWidthDp: Int) -> ClosedRange<Int> {
        1...maxColumns(widthSizeClass: widthSizeClass, isSingleColumnMode: false)
    }

    static func resolveHomeFeedGridColumns(contentWidthDp: Int, displayMode: Int, fixedColumnCount: Int, cardWidthPreset: HomeFeedCardWidthPreset, widthSizeClass: WindowWidthSizeClass = .medium) -> Int {
        let isSingleColumnMode = displayMode == 1
        if !isSingleColumnMode && fixedColumnCount > 0 {
            if contentWidthDp < 380 {
                return min(max(fixedColumnCount, 1), resolveHomeFeedPinchColumnBounds(widthSizeClass: widthSizeClass, contentWidthDp: contentWidthDp).upperBound)
            }
            return fixedColumnCount
        }
        let minColumnWidthDp = isSingleColumnMode ? 280 : (cardWidthPreset.minCardWidthDp ?? 180)
        let maxColumnsValue = maxColumns(widthSizeClass: widthSizeClass, isSingleColumnMode: isSingleColumnMode)
        let columns = contentWidthDp / max(1, minColumnWidthDp)
        let minColumns = (!isSingleColumnMode && contentWidthDp >= 300) ? 2 : 1
        return min(max(columns, minColumns), maxColumnsValue)
    }

    static func resolveHomeFeedPaneColumns(requestedColumns: Int, paneWidthDp: Int?, displayMode: Int, cardWidthPreset: HomeFeedCardWidthPreset) -> Int {
        guard let paneWidthDp = paneWidthDp else { return requestedColumns }
        let sizeClass = resolveWindowWidthSizeClass(Float(paneWidthDp))
        return min(requestedColumns, resolveHomeFeedGridColumns(contentWidthDp: paneWidthDp, displayMode: displayMode, fixedColumnCount: 0, cardWidthPreset: cardWidthPreset, widthSizeClass: sizeClass))
    }

    static func isCompactHomeFeedScreen(widthSizeClass: WindowWidthSizeClass) -> Bool {
        widthSizeClass == .compact
    }

    static func resolveHomeFeedStoredColumnCount(widthSizeClass: WindowWidthSizeClass, compactColumnCount: Int, defaultColumnCount: Int) -> Int {
        isCompactHomeFeedScreen(widthSizeClass: widthSizeClass) ? compactColumnCount : defaultColumnCount
    }

    static func resolveHomeFeedCardAspectRatio(widthSizeClass: WindowWidthSizeClass) -> Float {
        switch widthSizeClass {
        case .compact, .medium: return 16.0 / 10.0
        case .expanded, .large, .extraLarge: return 16.0 / 9.0
        }
    }
}