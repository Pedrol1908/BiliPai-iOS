import Foundation

/// 上游 settings/HomeLayoutPreviewPolicy.kt 的 Swift 对照：首页布局预览窗口（当前/紧凑 390x844/竖屏 900x1200/横屏 1280x800 与列数作用域匹配）。
enum HomePreviewWindow: String, CaseIterable, Equatable {
    case current, compact, portrait, landscape

    var sizeDp: (width: Float, height: Float) {
        switch self {
        case .current: return (0, 0)
        case .compact: return (390, 844)
        case .portrait: return (900, 1200)
        case .landscape: return (1280, 800)
        }
    }
    var label: String {
        switch self {
        case .current: return "当前"
        case .compact: return "紧凑"
        case .portrait: return "竖屏"
        case .landscape: return "横屏"
        }
    }
}

enum HomePreviewColumnScope: String, Equatable { case compact, widePortrait, wideLandscape }

func resolveHomePreviewColumnScope(widthDp: Float, heightDp: Float) -> HomePreviewColumnScope {
    if widthDp < 600 { return .compact }
    return widthDp > heightDp ? .wideLandscape : .widePortrait
}

func resolveHomePreviewWindowForEditing(_ window: HomePreviewWindow, currentWidthDp: Float, currentHeightDp: Float) -> HomePreviewWindow {
    let active: HomePreviewWindow
    switch resolveHomePreviewColumnScope(widthDp: currentWidthDp, heightDp: currentHeightDp) {
    case .compact: active = .compact
    case .widePortrait: active = .portrait
    case .wideLandscape: active = .landscape
    }
    return active == window ? .current : window
}