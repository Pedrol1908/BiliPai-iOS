import Foundation

/// 上游 login/CaptchaWebActivity.kt 的 Swift 对照：极验 Captcha 透明宿主参数与结果键（gt/challenge 为空直接失败；NO_USER_ACTION 标记）。
let CAPTCHA_WEB_EXTRA_GT = "gt"
let CAPTCHA_WEB_EXTRA_CHALLENGE = "challenge"
let CAPTCHA_WEB_RESULT_FAILED = 1
let CAPTCHA_WEB_KEY_VALIDATE = "validate"
let CAPTCHA_WEB_KEY_SECCODE = "seccode"
let CAPTCHA_WEB_KEY_CHALLENGE = "challenge"
let CAPTCHA_WEB_KEY_ERROR = "error"

struct CaptchaWebLaunchParams: Equatable {
    var gt: String
    var challenge: String
    var noUserActionFlag: Bool = true
}

func resolveCaptchaWebLaunch(gt: String?, challenge: String?) -> CaptchaWebLaunchParams {
    CaptchaWebLaunchParams(gt: gt ?? "", challenge: challenge ?? "", noUserActionFlag: true)
}

func shouldFailCaptchaWebImmediately(gt: String, challenge: String) -> Bool {
    gt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || challenge.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
}

func resolveCaptchaFailureMessage(_ raw: String?) -> String {
    let trimmed = raw?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return trimmed.isEmpty ? "验证失败" : trimmed
}