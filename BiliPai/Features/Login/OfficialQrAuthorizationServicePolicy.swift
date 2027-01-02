import Foundation

/// 上游 login/OfficialQrAuthorizationService.kt 的 Swift 对照：官方扫码授权（会话匹配仅比较 sessData/csrf/mid、6 条授权错误文案、登录态有效性/账号不一致/会话变化/缺 access_key/缺少请求详情门控、Web 码走 check+scene 并取 location/transient、确认时账号 mid 需与准备时一致）。
let QR_AUTH_ERR_EXPIRED = "当前 B 站登录态已失效，请先在 BiliPai 重新登录"
let QR_AUTH_ERR_MISMATCH = "当前账号与登录凭据不一致，请重新登录后扫码"
let QR_AUTH_ERR_CHANGED = "当前账号已变化，请重新扫码"
let QR_AUTH_ERR_NO_ACCESS_KEY = "本机缺少 App 登录凭证（access_key），请用 App 方式重新登录本应用后再扫码"
let QR_AUTH_ERR_NO_DETAILS = "无法获取登录请求信息，请刷新二维码后重试"
let QR_AUTH_DEFAULT_ACCESS_TOKEN_PLATFORM = "tv"

struct QrAuthorizationSessionSpec: Equatable {
    let sessData: String
    let csrf: String
    let mid: Int64?
    let buvid: String
    var accessToken: String = ""
    var accessTokenPlatform: String = QR_AUTH_DEFAULT_ACCESS_TOKEN_PLATFORM

    func matches(_ other: QrAuthorizationSessionSpec) -> Bool {
        sessData == other.sessData && csrf == other.csrf && mid == other.mid
    }
}

func resolveQrPrepareValidationErrorSpec(validationCode: Int, accountExists: Bool, isLogin: Bool, accountMid: Int64, sessionMid: Int64?) -> String? {
    if validationCode != 0 || !accountExists || !isLogin || accountMid <= 0 { return QR_AUTH_ERR_EXPIRED }
    if let sessionMid = sessionMid, sessionMid > 0, sessionMid != accountMid { return QR_AUTH_ERR_MISMATCH }
    return nil
}

func resolveQrVerifiedSessionErrorSpec(original: QrAuthorizationSessionSpec, verified: QrAuthorizationSessionSpec) -> String? {
    original.matches(verified) ? nil : QR_AUTH_ERR_CHANGED
}

func resolveQrAccessTokenErrorSpec(accessToken: String) -> String? {
    accessToken.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? QR_AUTH_ERR_NO_ACCESS_KEY : nil
}

func resolveQrWebSceneErrorSpec(sceneCode: Int, hasSceneData: Bool) -> String? {
    if sceneCode != 0 { return "获取扫码请求信息失败" }
    if !hasSceneData { return QR_AUTH_ERR_NO_DETAILS }
    return nil
}

func resolveQrConfirmAccountErrorSpec(validationCode: Int, accountExists: Bool, isLogin: Bool, accountMid: Int64, preparedMid: Int64) -> String? {
    if validationCode != 0 || !accountExists || !isLogin || accountMid != preparedMid { return "登录态已失效或账号已变化" }
    return nil
}

func normalizeQrLocationSpec(_ raw: String) -> String? {
    let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty ? nil : raw
}