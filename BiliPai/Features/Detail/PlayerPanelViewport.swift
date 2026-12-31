import Foundation

/// 上游 PlayerPanelViewport.kt 的 Swift 对照：横屏侧面板可见末端内缩量、多面板最小左边界与占用登记表。
struct PlayerPanelBounds: Equatable {
    let left: Int
    let top: Int
    let width: Int
    let height: Int
}

func resolvePlayerPanelVisibleEndInsetPx(playerRight: Int, bounds: PlayerPanelBounds, closeProgress: Float, dragDistancePx: Int? = nil) -> Int {
    if bounds.width <= 0 || bounds.height <= 0 || closeProgress >= 1 { return 0 }
    let drag = dragDistancePx ?? bounds.width
    let progress = min(max(closeProgress, 0), 1)
    let panelLeft = bounds.left + Int((Float(max(drag, 0)) * progress).rounded())
    return max(playerRight - panelLeft, 0)
}

func resolvePlayerPanelEndInsetPx(playerRight: Int, panels: [PlayerPanelBounds]) -> Int {
    let valid = panels.filter { $0.width > 0 && $0.height > 0 }
    guard let left = valid.map(\.left).min() else { return 0 }
    return max(playerRight - left, 0)
}

final class PlayerPanelViewportState {
    private struct Reservation {
        let bounds: PlayerPanelBounds
        let dragDistancePx: Int
        let closeProgressProvider: () -> Float
    }
    private var panels: [AnyHashable: Reservation] = [:]

    func reserve(owner: AnyHashable, bounds: PlayerPanelBounds, dragDistancePx: Int? = nil, closeProgressProvider: @escaping () -> Float = { 0 }) {
        panels[owner] = Reservation(bounds: bounds, dragDistancePx: dragDistancePx ?? bounds.width, closeProgressProvider: closeProgressProvider)
    }

    func release(owner: AnyHashable) { panels.removeValue(forKey: owner) }

    func endInsetPx(playerRight: Int) -> Int {
        panels.values.map { resolvePlayerPanelVisibleEndInsetPx(playerRight: playerRight, bounds: $0.bounds, closeProgress: $0.closeProgressProvider(), dragDistancePx: $0.dragDistancePx) }.max() ?? 0
    }
}