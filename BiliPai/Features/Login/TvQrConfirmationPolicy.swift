import Foundation

/// 上游 TvQrConfirmationPolicy.kt 的 Swift 对照：TV 扫码确认 Cookie 与表单 CSRF 同账号快照。
enum TvQrConfirmationError: Error, LocalizedError, Equatable {
    case missingCookie, missingCSRF, badCredentials

    var errorDescription: String? {
        switch self {
        case .missingCookie: return "当前 BiliPai 没有可用的登录 Cookie，请先登录本应用"
        case .missingCSRF: return "当前登录凭据缺少 bili_jct，请在本应用重新登录后扫码"
        case .badCredentials: return "当前登录凭据格式无效，请重新登录"
        }
    }
}

enum TvQrConfirmationPolicy {
    private static func isValidCredential(_ value: String) -> Bool {
        value.unicodeScalars.allSatisfy { scalar in
            let code = scalar.value
            return code >= 0x21 && code <= 0x7e && scalar != ";" && scalar != "\"" && scalar != "\\"
        }
    }

    static func buildTvQrConfirmationCookie(sessData: String, csrf: String, mid: Int64?, buvid3: String? = nil) throws -> String {
        guard !sessData.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { throw TvQrConfirmationError.missingCookie }
        guard !csrf.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { throw TvQrConfirmationError.missingCSRF }
        guard isValidCredential(sessData), isValidCredential(csrf) else { throw TvQrConfirmationError.badCredentials }
        var cookie = "SESSDATA=\(sessData); bili_jct=\(csrf)"
        if let mid, mid > 0 { cookie += "; DedeUserID=\(mid)" }
        if let buvid3, !buvid3.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { cookie += "; buvid3=\(buvid3)" }
        return cookie
    }
}
