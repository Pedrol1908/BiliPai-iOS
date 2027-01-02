import Foundation

/// 上游 login/CaptchaManager.kt 的 Swift 对照：极验 WebView 验证与 RSA 密码加密（JS 桥名 Android、salt+password、RSA/ECB/PKCS1Padding、渲染进程崩溃回收）。
let GEETEST_JS_BRIDGE_NAME = "Android"
let GEETEST_RSA_TRANSFORMATION = "RSA/ECB/PKCS1Padding"

enum GeetestCaptchaOutcome: Equatable {
    case success(validate: String, seccode: String, challenge: String)
    case failed(String)
    case cancelled
}

struct CaptchaManagerSpec: Equatable {
    var javaScriptEnabled: Bool = true
    var domStorageEnabled: Bool = true
    var cacheDisabled: Bool = true
    var darkMode: Bool
    var rendererGoneRecovers: Bool = true
    var showsLoadingPage: Bool = true
}

func resolveCaptchaManagerSpec(isDarkMode: Bool) -> CaptchaManagerSpec {
    CaptchaManagerSpec(darkMode: isDarkMode)
}

func buildGeetestPasswordPlaintext(password: String, salt: String) -> String { salt + password }

func normalizeRsaPublicKeyPem(_ publicKey: String) -> String {
    publicKey
        .replacingOccurrences(of: "-----BEGIN PUBLIC KEY-----", with: "")
        .replacingOccurrences(of: "-----END PUBLIC KEY-----", with: "")
        .components(separatedBy: .whitespacesAndNewlines)
        .joined()
}

func resolveGeetestRenderProcessGoneOutcome() -> GeetestCaptchaOutcome { .failed("网页渲染已停止") }

func shouldReportGeetestSuccess(validate: String, seccode: String) -> Bool {
    !validate.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !seccode.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
}