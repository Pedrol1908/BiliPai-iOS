import Foundation

/// 上游 following/FanManagementViewModel.kt 的 Swift 对照：粉丝管理状态（当前账号身份、是否粉丝、移除中）与加载/移除门控。
struct FanManagementState: Equatable {
    var accountId: String = ""
    var accountMid: Int64 = 0
    var isFan: Bool? = nil
    var removing: Bool = false
}

func canLoadFanManagement(state: FanManagementState, targetMid: Int64, currentAccountMatches: Bool) -> Bool {
    currentAccountMatches && targetMid > 0 && state.accountMid > 0 && state.accountMid != targetMid && !state.removing
}

func canRemoveFan(state: FanManagementState, currentAccountMatches: Bool) -> Bool {
    currentAccountMatches && state.isFan == true && !state.removing
}

/// 收到移除成功事件：仅目标 mid、账号校验通过且身份一致时取消进行中的加载并把 isFan 置为 false。
func applyFanRemovedEvent(state: inout FanManagementState, eventMid: Int64, targetMid: Int64, eventAccountMatches: Bool) -> Bool {
    if eventMid != targetMid || !eventAccountMatches { return false }
    state.isFan = false
    state.removing = false
    return true
}

func resolveFanManagementLoadResult(state: inout FanManagementState, result: Bool?, requestStillCurrent: Bool) {
    if requestStillCurrent { state.isFan = result }
}

func resolveFanManagementStartRemove(state: inout FanManagementState) {
    state.removing = true
}

func resolveFanManagementRemoveFailed(state: inout FanManagementState) {
    state.removing = false
}