import Foundation

/// 上游 following/FollowGroupOrderViewModel.kt 的 Swift 对照：关注分组排序（状态默认值、dirty=原顺序与草稿 tagid 序列不同、加载/移动/保存门控、加载仅保留可排序分组并回退「加载分组失败」、保存成功同步草稿、失败保留排序并回退「保存失败，排序已保留」）。
struct FollowGroupOrderStateSpec: Equatable {
    var identityMid: Int64 = 0
    var originalTagIds: [Int64]? = nil
    var draftTagIds: [Int64] = []
    var loading: Bool = false
    var saving: Bool = false
    var error: String? = nil
    var saved: Bool = false
    var dirty: Bool {
        guard let original = originalTagIds else { return false }
        return original != draftTagIds
    }
}

func shouldLoadFollowGroupOrderSpec(isCurrentIdentity: Bool, loading: Bool, saving: Bool) -> Bool {
    isCurrentIdentity && !loading && !saving
}

func resolveFollowGroupOrderLoadStartSpec(_ state: FollowGroupOrderStateSpec) -> FollowGroupOrderStateSpec {
    var next = state
    next.loading = true
    next.error = nil
    next.saved = false
    return next
}

func resolveFollowGroupOrderLoadSuccessSpec(_ state: FollowGroupOrderStateSpec, sortableTagIds: [Int64]) -> FollowGroupOrderStateSpec {
    var next = state
    next.originalTagIds = sortableTagIds
    next.draftTagIds = sortableTagIds
    next.loading = false
    return next
}

func resolveFollowGroupOrderLoadFailureSpec(_ state: FollowGroupOrderStateSpec, errorMessage: String?) -> FollowGroupOrderStateSpec {
    var next = state
    next.loading = false
    let trimmed = (errorMessage ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    next.error = trimmed.isEmpty ? "加载分组失败" : errorMessage
    return next
}

func shouldApplyFollowGroupMoveSpec(isCurrentIdentity: Bool, loading: Bool, saving: Bool) -> Bool {
    isCurrentIdentity && !loading && !saving
}

func shouldSaveFollowGroupOrderSpec(isCurrentIdentity: Bool, loading: Bool, saving: Bool, dirty: Bool) -> Bool {
    isCurrentIdentity && !loading && !saving && dirty
}

func resolveFollowGroupOrderSaveFailureSpec(_ state: FollowGroupOrderStateSpec, errorMessage: String?) -> FollowGroupOrderStateSpec {
    var next = state
    next.saving = false
    let trimmed = (errorMessage ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    next.error = trimmed.isEmpty ? "保存失败，排序已保留" : errorMessage
    return next
}

func resolveFollowGroupOrderSaveSuccessSpec(_ state: FollowGroupOrderStateSpec) -> FollowGroupOrderStateSpec {
    var next = state
    next.originalTagIds = state.draftTagIds
    next.saving = false
    next.saved = true
    return next
}

func resolveFollowGroupOrderConsumeSavedSpec(_ state: FollowGroupOrderStateSpec) -> FollowGroupOrderStateSpec {
    var next = state
    next.saved = false
    return next
}