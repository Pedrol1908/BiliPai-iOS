import Foundation

/// 上游 video/ui/overlay/PlayerControlRows.kt 的 Swift 对照：播放器控制行（主/次行布局、控件尺寸、选中与状态语义、手势排除与触控目标）。
struct PlayerControlRowItemSpec: Equatable {
    var id: String
    var selected: Bool
    var stateDescription: String?
    var enabled: Bool
}

struct PlayerControlRowsSpec: Equatable {
    var rows: [[PlayerControlRowItemSpec]]
    var controlHeightDp: Float = 44
    var usesGestureExclusion: Bool = true
    var minTouchSizeDp: Float = 44
}

func resolvePlayerControlRowsSpec(primaryIds: [(id: String, selected: Bool, state: String?)], secondaryIds: [(id: String, selected: Bool, state: String?)], enabled: Bool) -> PlayerControlRowsSpec {
    let primary = primaryIds.map { PlayerControlRowItemSpec(id: $0.id, selected: $0.selected, stateDescription: $0.state, enabled: enabled) }
    let secondary = secondaryIds.map { PlayerControlRowItemSpec(id: $0.id, selected: $0.selected, stateDescription: $0.state, enabled: enabled) }
    return PlayerControlRowsSpec(rows: [primary, secondary].filter { !$0.isEmpty })
}

func shouldExcludePlayerControlRowForSystemGestures(_ spec: PlayerControlRowsSpec) -> Bool { spec.usesGestureExclusion }