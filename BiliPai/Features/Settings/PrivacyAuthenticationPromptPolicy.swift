import Foundation

/// 上游 privacy/PrivacyAuthenticationPrompt.kt 的 Swift 对照：隐私解锁（API 28..29 直走系统锁屏凭据、强生物识别+设备凭据组合、取消类错误码统一「已取消解锁」、其它错误用系统串或回退「解锁失败，请稍后重试」、两种原因各自的不可用提示与凭据确认取消文案）。
let PRIVACY_AUTH_CONSECUTIVE_LEGACY_API_RANGE = 28...29
let PRIVACY_AUTH_CANCELLED_MESSAGE = "已取消解锁"
let PRIVACY_AUTH_ERROR_RETRY_MESSAGE = "解锁失败，请稍后重试"
let PRIVACY_AUTH_CHANGE_LOCK_UNAVAILABLE_MESSAGE = "请先设置系统锁屏，再更改隐私验证设置"
let PRIVACY_AUTH_OPEN_CONTENT_UNAVAILABLE_MESSAGE = "请先设置系统锁屏后再解锁隐私内容"

func shouldUseLegacyDeviceCredentialPathSpec(sdkInt: Int) -> Bool {
    PRIVACY_AUTH_CONSECUTIVE_LEGACY_API_RANGE.contains(sdkInt)
}

func resolvePrivacyAuthenticationErrorMessageSpec(errorCode: Int, errorString: String) -> String {
    if errorCode == 10 || errorCode == 13 || errorCode == 5 { return PRIVACY_AUTH_CANCELLED_MESSAGE }
    let trimmed = errorString.trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty ? PRIVACY_AUTH_ERROR_RETRY_MESSAGE : errorString
}

func resolvePrivacyAuthenticationUnavailableMessageSpec(reason: String) -> String {
    if reason == "CHANGE_PRIVACY_LOCK" { return PRIVACY_AUTH_CHANGE_LOCK_UNAVAILABLE_MESSAGE }
    return PRIVACY_AUTH_OPEN_CONTENT_UNAVAILABLE_MESSAGE
}

func resolvePrivacyCredentialIntentResultSpec(intentAvailable: Bool, isResumed: Bool, resultOk: Bool) -> String {
    if !intentAvailable { return "UNAVAILABLE" }
    if !isResumed { return "NO_RESULT" }
    return resultOk ? "SUCCESS" : "CANCELLED"
}