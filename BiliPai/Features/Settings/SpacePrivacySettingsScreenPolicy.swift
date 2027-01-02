import Foundation

/// 上游 settings/screen/SpacePrivacySettingsScreen.kt 的 Swift 对照：空间隐私设置页（账号身份不匹配回退 loading 状态、保存中返回无效、有改动返回先确认放弃、返回面板启用条件与确认态随账号 mid/generation 重置）。
func shouldUseSpacePrivacyModelStateSpec(identityMatches: Bool) -> Bool {
    identityMatches
}

func resolveSpacePrivacyRequestBackSpec(saving: Bool, dirty: Bool) -> String {
    if saving { return "IGNORE" }
    if dirty { return "CONFIRM_DISCARD" }
    return "GO_BACK"
}

func shouldEnableSpacePrivacyBackHandlerSpec(dirty: Bool, saving: Bool) -> Bool {
    dirty || saving
}

func shouldResetSpacePrivacyDiscardConfirmSpec(previousMid: Int64, previousGeneration: Int64, currentMid: Int64, currentGeneration: Int64) -> Bool {
    previousMid != currentMid || previousGeneration != currentGeneration
}