import Foundation

/// 上游 audio/bgm/BgmDetailViewModel.kt 的 Swift 对照：BGM 详情（状态默认 loading=true/revision=0、请求三元组+showVideos 变化才刷新、愿望开关请求 2/1 与计数 ±1 钳底 0、未登录提示「请先登录」与失败回退「点赞失败」、更新中/加载中禁止刷新与操作）。
struct BgmDetailUiStateSpec: Equatable {
    var detailId: String? = nil
    var wishListen: Bool = false
    var wishCount: Int = 0
    var videos: [String] = []
    var loading: Bool = true
    var error: String? = nil
    var updatingWish: Bool = false
    var revision: Int = 0
}

struct BgmDetailRequestKeySpec: Equatable {
    let musicId: String
    let aid: Int64
    let cid: Int64
    let videosOnly: Bool
}

func shouldRefreshBgmDetailOnInitializeSpec(previous: BgmDetailRequestKeySpec?, next: BgmDetailRequestKeySpec) -> Bool {
    previous != next
}

func shouldRefreshBgmDetailSpec(updatingWish: Bool, hasRequest: Bool) -> Bool {
    !updatingWish && hasRequest
}

func resolveBgmDetailRefreshSuccessSpec(detailId: String?, wishListen: Bool, wishCount: Int, videos: [String], revision: Int, detailError: String?, videosError: String?) -> BgmDetailUiStateSpec {
    BgmDetailUiStateSpec(detailId: detailId, wishListen: wishListen, wishCount: wishCount, videos: videos, loading: false, error: detailError ?? videosError, updatingWish: false, revision: revision + 1)
}

struct BgmWishToggleGateSpec: Equatable {
    let allowed: Bool
    let requiresLogin: Bool
    let sendsRequest: Bool
}

func resolveBgmWishToggleGateSpec(updatingWish: Bool, loading: Bool, hasDetail: Bool, hasSession: Bool, hasCsrf: Bool) -> BgmWishToggleGateSpec {
    if updatingWish || loading || !hasDetail { return BgmWishToggleGateSpec(allowed: false, requiresLogin: false, sendsRequest: false) }
    if !hasSession || !hasCsrf { return BgmWishToggleGateSpec(allowed: false, requiresLogin: true, sendsRequest: false) }
    return BgmWishToggleGateSpec(allowed: true, requiresLogin: false, sendsRequest: true)
}

func resolveBgmWishRequestKindSpec(oldWishListen: Bool) -> Int {
    oldWishListen ? 2 : 1
}

func resolveBgmWishCountAfterToggleSpec(wishCount: Int, oldWishListen: Bool) -> Int {
    max(wishCount + (oldWishListen ? -1 : 1), 0)
}

func resolveBgmDetailErrorMessageSpec(code: Int, rawMessage: String) -> String {
    let trimmed = rawMessage.trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty ? "点赞失败 (\(code))" : rawMessage
}