import Foundation

/// 上游 space/SpaceUpowerRankViewModel.kt 的 Swift 对照：UP 主充电排行（等级页签与「全部」null 语义、切级清空列表并重载、同值不重载、重试重置错误、旧筛选响应丢弃、elec 回退映射 avatar 空回退 face/day=0 与 total<=0 或空列表返回 nil、请求参数与错误回退「获取充电排行失败」）。
struct SpaceUpowerLevelTabSpec: Equatable {
    let privilegeType: Int
    let name: String
    let memberTotal: Int
}

struct SpaceUpowerUiStateSpec: Equatable {
    var upName: String = ""
    var totalCount: Int64 = 0
    var isLoading: Bool = true
    var error: String? = nil
    var items: [String] = []
    var levelTabs: [SpaceUpowerLevelTabSpec] = []
    var selectedPrivilegeType: Int? = nil
}

struct SpaceUpowerRequestParamsSpec: Equatable {
    let upMid: Int64
    let pn: Int
    let ps: Int
    let privilegeType: Int?
    let mobiApp: String
    let webLocation: String
}

let SPACE_UPOWER_RANK_ERROR_FALLBACK = "获取充电排行失败"
let SPACE_UPOWER_ELEC_FALLBACK_BUILD = "8430300"

func resolveSpaceUpowerRequestParamsSpec(upMid: Int64, selectedPrivilegeType: Int?) -> SpaceUpowerRequestParamsSpec {
    SpaceUpowerRequestParamsSpec(upMid: upMid, pn: 1, ps: 100, privilegeType: selectedPrivilegeType, mobiApp: "web", webLocation: "333.1196")
}

func resolveSpaceUpowerSelectLevelSpec(currentSelected: Int?, target: Int?) -> (changed: Bool, clearsItems: Bool, setsLoading: Bool, clearsError: Bool) {
    if currentSelected == target { return (false, false, false, false) }
    return (true, true, true, true)
}

func resolveSpaceUpowerRetryStateSpec(_ state: SpaceUpowerUiStateSpec) -> SpaceUpowerUiStateSpec {
    var next = state
    next.isLoading = true
    next.error = nil
    return next
}

func shouldApplySpaceUpowerResponseSpec(requestSelectedType: Int?, currentSelectedType: Int?) -> Bool {
    requestSelectedType == currentSelectedType
}

func resolveSpaceUpowerErrorMessageSpec(rawMessage: String) -> String {
    let trimmed = rawMessage.trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty ? SPACE_UPOWER_RANK_ERROR_FALLBACK : rawMessage
}

struct SpaceUpowerElecUserSpec: Equatable {
    let mid: Int64
    let uname: String
    let avatar: String
    let face: String
}

func resolveSpaceUpowerElecFallbackSpec(code: Int, total: Int64, users: [SpaceUpowerElecUserSpec]) -> (items: [String], total: Int64)? {
    if code != 0 || total <= 0 { return nil }
    let mapped = users.map { user -> String in
        let avatar = user.avatar.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? user.face : user.avatar
        return "\(user.mid)|\(user.uname)|\(avatar)|0"
    }
    if mapped.isEmpty { return nil }
    return (mapped, total)
}