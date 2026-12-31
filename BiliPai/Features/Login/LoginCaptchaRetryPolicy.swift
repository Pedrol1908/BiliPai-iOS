import Foundation

/// 登录验证码重试解析结果（对应上游 CaptchaData / GeetestData）。
struct LoginCaptchaData: Equatable {
    let token: String
    let gt: String
    let challenge: String
    let type: String
}

/// 上游 LoginCaptchaRetryPolicy.kt 的 Swift 对照：解析 -105 重试 URL 中的极验参数。
enum LoginCaptchaRetryPolicy {
    static func parseLoginRecaptchaURL(_ raw: String) -> LoginCaptchaData? {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let question = trimmed.firstIndex(of: "?") else { return nil }
        var query = String(trimmed[trimmed.index(after: question)...])
        if let hash = query.firstIndex(of: "#") { query = String(query[..<hash]) }
        guard !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
        var params: [String: String] = [:]
        for segment in query.split(separator: "&", omittingEmptySubsequences: true) {
            let parts = segment.split(separator: "=", maxSplits: 1, omittingEmptySubsequences: false)
            let rawKey = parts.first.map(String.init) ?? ""
            let rawValue = parts.count > 1 ? String(parts[1]) : ""
            guard !rawKey.isEmpty else { continue }
            params[decode(rawKey)] = decode(rawValue)
        }
        let token = params["recaptcha_token"] ?? ""
        let gt = params["gee_gt"] ?? ""
        let challenge = params["gee_challenge"] ?? ""
        guard !token.isEmpty, !gt.isEmpty, !challenge.isEmpty else { return nil }
        return LoginCaptchaData(token: token, gt: gt, challenge: challenge, type: "geetest")
    }

    private static func decode(_ value: String) -> String {
        let replaced = value.replacingOccurrences(of: "+", with: " ")
        return replaced.removingPercentEncoding ?? value
    }
}
