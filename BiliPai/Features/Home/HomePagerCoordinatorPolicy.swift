import Foundation

/// 上游 home/HomePagerCoordinator.kt 的 Swift 对照：首页 Tab 程序切页协调（点击同步占有切页状态、统计在途切页、保留标签身份与对齐状态）。
struct HomePagerCoordinatorState: Equatable {
    var retainedEntryId: String? = nil
    var hasSynced: Bool = false
    var lastDrivenCategory: String? = nil
    var lastDrivenEntryId: String? = nil
    var switchesInFlight: Int = 0

    var isSwitching: Bool { switchesInFlight > 0 }
}

func beginHomePagerSelection(_ state: inout HomePagerCoordinatorState) {
    state.switchesInFlight += 1
}

func endHomePagerSelection(_ state: inout HomePagerCoordinatorState) {
    state.switchesInFlight = max(state.switchesInFlight - 1, 0)
}

func shouldTreatInitialHomePagerSelectionAsSynced(initialPage: Int, targetIndex: Int) -> Bool {
    initialPage == targetIndex
}

func shouldBlockReverseSyncDuringHomePagerSwitch(_ state: HomePagerCoordinatorState) -> Bool { state.switchesInFlight > 0 }