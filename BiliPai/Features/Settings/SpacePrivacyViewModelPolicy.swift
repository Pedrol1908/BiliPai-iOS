import Foundation

/// 上游 settings/SpacePrivacyViewModel.kt 的 Swift 对照：空间隐私（原版/草稿映射、changes 差异、加载三门控与未登录提示「请先登录后管理空间公开范围」、修改门控、保存成功事件「空间公开范围已保存」与失败保留草稿回退文案）。
let SPACE_PRIVACY_LOGIN_FIRST_MESSAGE = "请先登录后管理空间公开范围"
let SPACE_PRIVACY_LOAD_FAIL_MESSAGE = "加载失败，请重试"
let SPACE_PRIVACY_SAVED_MESSAGE = "空间公开范围已保存"
let SPACE_PRIVACY_SAVE_FAIL_KEPT_MESSAGE = "保存失败，修改已保留，请重试"

struct SpacePrivacyUiStateSpec: Equatable {
    var identityMid: Int64 = 0
    var original: [String: Int]? = nil
    var draft: [String: Int] = [:]
    var loading: Bool = false
    var saving: Bool = false
    var error: String? = nil
}

func spacePrivacyChangesSpec(original: [String: Int]?, draft: [String: Int]) -> [String: Int] {
    guard let original = original else { return [:] }
    var changes: [String: Int] = [:]
    for (key, value) in draft {
        if original[key] != value { changes[key] = value }
    }
    return changes
}

func resolveSpacePrivacyLoadGateSpec(isCurrentIdentity: Bool, loading: Bool, saving: Bool, hasChanges: Bool, identityMid: Int64) -> String {
    if !isCurrentIdentity || loading || saving || hasChanges { return "SKIP" }
    if identityMid <= 0 { return "LOGIN_REQUIRED" }
    return "LOAD"
}

func resolveSpacePrivacyLoadFailureSpec(_ state: SpacePrivacyUiStateSpec, errorMessage: String?) -> SpacePrivacyUiStateSpec {
    var next = state
    next.loading = false
    let trimmed = (errorMessage ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    next.error = trimmed.isEmpty ? SPACE_PRIVACY_LOAD_FAIL_MESSAGE : errorMessage
    return next
}

func shouldApplySpacePrivacyChangeSpec(isCurrentIdentity: Bool, loading: Bool, saving: Bool, originalHasField: Bool) -> Bool {
    isCurrentIdentity && !loading && !saving && originalHasField
}

func shouldSaveSpacePrivacySpec(isCurrentIdentity: Bool, loading: Bool, saving: Bool, hasChanges: Bool) -> Bool {
    isCurrentIdentity && !loading && !saving && hasChanges
}

func resolveSpacePrivacySaveEventSpec(success: Bool, errorMessage: String?) -> String {
    if success { return SPACE_PRIVACY_SAVED_MESSAGE }
    let trimmed = (errorMessage ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty ? SPACE_PRIVACY_SAVE_FAIL_KEPT_MESSAGE : errorMessage!
}