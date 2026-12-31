import Foundation

/// 上游 LoginRiskPolicy.kt 的 Swift 对照：密码登录风控挑战识别、风控 URL 解析、安全中心短信与 OAuth 参数。
struct RiskVerifyParams: Equatable {
    let tmpToken: String
    let requestId: String
    let source: String
    let refererUrl: String
}

struct LoginRiskData: Equatable {
    var status: Int = 0
    var url: String = ""
}

enum LoginRiskPolicy {
    static func isPasswordLoginRiskChallenge(data: LoginRiskData?) -> Bool {
        guard let data = data else { return false }
        return data.status == 2 && !data.url.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private static func urlDecode(_ value: String) -> String {
        value.removingPercentEncoding ?? value
    }

    static func parseRiskVerifyUrl(_ url: String) -> RiskVerifyParams? {
        let normalized = url.trimmingCharacters(in: .whitespacesAndNewlines)
        if normalized.isEmpty { return nil }
        guard let qIndex = normalized.firstIndex(of: "?") else { return nil }
        var query = String(normalized[normalized.index(after: qIndex)...])
        if let hash = query.firstIndex(of: "#") { query = String(query[..<hash]) }
        if query.isEmpty { return nil }
        var params: [String: String] = [:]
        for segment in query.split(separator: "&", omittingEmptySubsequences: false) {
            let part = String(segment)
            if part.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { continue }
            let pieces = part.split(separator: "=", maxSplits: 1, omittingEmptySubsequences: false).map(String.init)
            if pieces.isEmpty { continue }
            let key = urlDecode(pieces[0])
            if key.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { continue }
            let value = pieces.count > 1 ? urlDecode(pieces[1]) : ""
            params[key] = value
        }
        let tmpToken = (params["tmp_token"] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let requestId = (params["request_id"] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let rawSource = (params["source"] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let source = rawSource.isEmpty ? "risk" : rawSource
        if tmpToken.isEmpty || requestId.isEmpty { return nil }
        return RiskVerifyParams(tmpToken: tmpToken, requestId: requestId, source: source, refererUrl: normalized)
    }

    static func buildSafeCenterSmsSendParams(tmpCode: String, recaptchaToken: String, challenge: String, validate: String, seccode: String, smsType: String = "loginTelCheck") -> [String: String] {
        return [
            "disable_rcmd": "0",
            "sms_type": smsType,
            "tmp_code": tmpCode,
            "gee_challenge": challenge,
            "gee_validate": validate,
            "gee_seccode": seccode,
            "recaptcha_token": recaptchaToken
        ]
    }

    static func buildSafeCenterSmsVerifyParams(code: String, tmpCode: String, requestId: String, source: String, captchaKey: String, type: String = "loginTelCheck") -> [String: String] {
        return [
            "type": type,
            "code": code,
            "tmp_code": tmpCode,
            "request_id": requestId,
            "source": source,
            "captcha_key": captchaKey
        ]
    }

    static func buildOauth2AccessTokenParams(code: String, buvid: String, timestampSeconds: Int64) -> [String: String] {
        return [
            "appkey": ANDROID_HD_APP_KEY,
            "build": "2001100",
            "buvid": buvid,
            "code": code,
            "disable_rcmd": "0",
            "grant_type": "authorization_code",
            "local_id": buvid,
            "mobi_app": "android_hd",
            "platform": "android",
            "ts": String(timestampSeconds)
        ]
    }
}