import Foundation

/// 上游 LoginCookieImportPolicy.kt 的 Swift 对照：解析粘贴的 Cookie 请求头。
struct ImportedLoginCookies: Equatable {
    let sessData: String
    let csrf: String?
    let buvid3: String?
    let dedeUserId: String?
    let values: [String: String]

    func toCookieHeader() -> String {
        values.map { "\($0.key)=\($0.value)" }.joined(separator: "; ")
    }
}

enum LoginCookieImportPolicy {
    static func parseLoginCookieHeader(_ rawCookieHeader: String) -> ImportedLoginCookies? {
        var values: [String: String] = [:]
        for line in rawCookieHeader.components(separatedBy: .newlines) {
            var trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
            for prefix in ["Cookie:", "cookie:", "Set-Cookie:", "set-cookie:"] where trimmed.hasPrefix(prefix) {
                trimmed = String(trimmed.dropFirst(prefix.count))
                break
            }
            for segment in trimmed.split(separator: ";") {
                let part = segment.trimmingCharacters(in: .whitespacesAndNewlines)
                guard let separator = part.firstIndex(of: "="), separator != part.startIndex else { continue }
                let name = part[..<separator].trimmingCharacters(in: .whitespacesAndNewlines)
                var value = String(part[part.index(after: separator)...]).trimmingCharacters(in: .whitespacesAndNewlines)
                if value.count >= 2, value.hasPrefix("\""), value.hasSuffix("\"") {
                    value = String(value.dropFirst().dropLast())
                }
                if !name.isEmpty { values[name] = value }
            }
        }
        let sessData = values["SESSDATA"] ?? ""
        guard !sessData.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
        return ImportedLoginCookies(sessData: sessData, csrf: values["bili_jct"], buvid3: values["buvid3"], dedeUserId: values["DedeUserID"], values: values)
    }
}
