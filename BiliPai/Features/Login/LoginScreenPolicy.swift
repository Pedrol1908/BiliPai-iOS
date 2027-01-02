import Foundation

/// 上游 login/LoginScreen.kt 的 Swift 对照：登录页（6 种登录方式与 BILIPAI_TRANSFER 开关、TV 扫码推荐理由、验证码请求 Sms/Password 两类型）。
let ENABLE_BILIPAI_TRANSFER = true
let QR_LOGIN_RECOMMENDED_REASON = "推荐使用 TV 扫码登录，可获得更完整的播放登录态并解锁高画质播放能力。"

enum LoginMethodSpec: String, Equatable {
    case tvQr = "TV_QR"
    case officialTvScan = "OFFICIAL_TV_SCAN"
    case password = "PASSWORD"
    case sms = "SMS"
    case cookieImport = "COOKIE_IMPORT"
    case bilipaiTransfer = "BILIPAI_TRANSFER"
}

enum CaptchaRequestSpec: Equatable {
    case sms(phone: String, countryCid: Int)
    case password(phone: String, password: String)
}

func resolveAvailableLoginMethodsSpec(transferEnabled: Bool = ENABLE_BILIPAI_TRANSFER) -> [LoginMethodSpec] {
    let all: [LoginMethodSpec] = [.tvQr, .officialTvScan, .password, .sms, .cookieImport, .bilipaiTransfer]
    if transferEnabled { return all }
    return all.filter { $0 != .bilipaiTransfer }
}

func resolveQrLoginReasonSpec() -> String {
    QR_LOGIN_RECOMMENDED_REASON
}