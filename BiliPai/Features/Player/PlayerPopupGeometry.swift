import Foundation

/// 上游 video/ui/components/PlayerPopupGeometry.kt 的 Swift 对照：播放器弹窗锚点收回安全区、视口高度与按布局方向/锚点计算偏移。
enum PlayerListPopupPlacement: Equatable {
    case center, endBottom, start, end, anchorEnd
}

struct PlayerPopupIntRect: Equatable {
    let left: Int
    let top: Int
    let right: Int
    let bottom: Int

    var width: Int { right - left }
    var height: Int { bottom - top }
}

struct PlayerPopupIntSize: Equatable {
    let width: Int
    let height: Int
}

struct PlayerPopupIntOffset: Equatable {
    let x: Int
    let y: Int
}

struct PlayerPopupViewport: Equatable {
    let bounds: PlayerPopupIntRect
    let maxHeight: Int
}

private func clampPlayerPopupValue(_ value: Int, _ low: Int, _ high: Int) -> Int {
    if low > high { return low }
    return min(max(value, low), high)
}

func resolvePlayerPopupAnchorBounds(anchor: PlayerPopupIntRect, safe: PlayerPopupIntRect) -> PlayerPopupIntRect {
    PlayerPopupIntRect(
        left: clampPlayerPopupValue(anchor.left, safe.left, safe.right),
        top: clampPlayerPopupValue(anchor.top, safe.top, safe.bottom),
        right: clampPlayerPopupValue(anchor.right, safe.left, safe.right),
        bottom: clampPlayerPopupValue(anchor.bottom, safe.top, safe.bottom)
    )
}

func resolvePlayerPopupViewport(safeWindowBounds: PlayerPopupIntRect, requestedMaxHeight: Int?, horizontalMargin: Int, verticalMargin: Int, anchorBounds: PlayerPopupIntRect? = nil, anchorGap: Int = 0) -> PlayerPopupViewport {
    let horizontalInset = clampPlayerPopupValue(horizontalMargin, 0, max(safeWindowBounds.width, 0) / 2)
    let verticalInset = clampPlayerPopupValue(verticalMargin, 0, max(safeWindowBounds.height, 0) / 2)
    let bounds = PlayerPopupIntRect(
        left: safeWindowBounds.left + horizontalInset,
        top: safeWindowBounds.top + verticalInset,
        right: safeWindowBounds.right - horizontalInset,
        bottom: safeWindowBounds.bottom - verticalInset
    )
    let availableHeight: Int
    if let anchor = anchorBounds {
        let below = clampPlayerPopupValue(bounds.bottom - anchor.bottom - anchorGap, 0, bounds.height)
        let above = clampPlayerPopupValue(anchor.top - bounds.top - anchorGap, 0, bounds.height)
        availableHeight = max(below, above)
    } else {
        availableHeight = bounds.height
    }
    let maxHeight = clampPlayerPopupValue(requestedMaxHeight ?? availableHeight, 0, availableHeight)
    return PlayerPopupViewport(bounds: bounds, maxHeight: maxHeight)
}

func resolvePlayerPopupOffset(viewport: PlayerPopupIntRect, popupSize: PlayerPopupIntSize, placement: PlayerListPopupPlacement, anchorBounds: PlayerPopupIntRect, isLtr: Bool, anchorGap: Int, horizontalAnchorMargin: Int = 0) -> PlayerPopupIntOffset {
    let endX = isLtr ? anchorBounds.right - popupSize.width - horizontalAnchorMargin : anchorBounds.left + horizontalAnchorMargin
    let belowY = anchorBounds.bottom + anchorGap
    let aboveY = anchorBounds.top - anchorGap - popupSize.height
    let belowSpace = viewport.bottom - belowY
    let aboveSpace = anchorBounds.top - anchorGap - viewport.top
    let x: Int
    switch placement {
    case .center:
        x = viewport.left + (viewport.width - popupSize.width) / 2
    case .endBottom:
        x = isLtr ? viewport.right - popupSize.width : viewport.left
    case .start:
        x = isLtr ? anchorBounds.left + horizontalAnchorMargin : anchorBounds.right - popupSize.width - horizontalAnchorMargin
    case .end, .anchorEnd:
        x = endX
    }
    let y: Int
    switch placement {
    case .center:
        y = viewport.top + (viewport.height - popupSize.height) / 2
    case .endBottom:
        y = viewport.bottom - popupSize.height
    case .anchorEnd:
        if popupSize.height <= aboveSpace { y = aboveY }
        else if popupSize.height <= belowSpace { y = belowY }
        else if aboveSpace >= belowSpace { y = aboveY }
        else { y = belowY }
    case .start, .end:
        if popupSize.height <= belowSpace { y = belowY }
        else if popupSize.height <= aboveSpace { y = aboveY }
        else { y = anchorBounds.top + (anchorBounds.height - popupSize.height) / 2 }
    }
    let maxX = max(viewport.right - popupSize.width, viewport.left)
    let maxY = max(viewport.bottom - popupSize.height, viewport.top)
    return PlayerPopupIntOffset(
        x: min(max(x, viewport.left), maxX),
        y: min(max(y, viewport.top), maxY)
    )
}