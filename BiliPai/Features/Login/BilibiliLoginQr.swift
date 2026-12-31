import Foundation

/// 上游 BilibiliLoginQr.kt 的 Swift 对照：解析登录二维码链接并生成确认页地址。
enum BilibiliLoginQrType: Equatable {
    case web, tv
    var label: String { self == .web ? "网页" : "TV" }
}

struct BilibiliLoginQr: Equatable {
    let type: BilibiliLoginQrType
    let key: String
    let usesAccountPage: Bool

    init(type: BilibiliLoginQrType, key: String, usesAccountPage: Bool = false) {
        self.type = type
        self.key = key
        self.usesAccountPage = usesAccountPage
    }

    var origin: String {
        usesAccountPage ? "https://account.bilibili.com" : "https://passport.bilibili.com"
    }

    var confirmationPage: String {
        switch type {
        case .web:
            return usesAccountPage
                ? "https://account.bilibili.com/h5/account-h5/auth/scan-web?qrcode_key=\(key)"
                : "https://passport.bilibili.com/h5-app/passport/login/scan?qrcode_key=\(key)"
        case .tv:
            return "https://passport.bilibili.com/x/passport-tv-login/h5/qrcode/auth?auth_code=\(key)"
        }
    }
}

enum BilibiliLoginQrParser {
    private static let keyRegex = try! NSRegularExpression(pattern: "^[0-9a-fA-F]{32}$")

    static func parseBilibiliLoginQr(_ raw: String) -> BilibiliLoginQr? {
        guard raw.utf8.count <= 4096 else { return nil }
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let components = URLComponents(string: trimmed),
              components.scheme == "https",
              components.port == nil || components.port == 443,
              components.user == nil, components.password == nil, components.fragment == nil,
              let host = components.host else { return nil }
        let type: BilibiliLoginQrType
        switch (host, components.path) {
        case ("account.bilibili.com", "/h5/account-h5/auth/scan-web"): type = .web
        case ("passport.bilibili.com", "/h5-app/passport/login/scan"): type = .web
        case ("passport.bilibili.com", "/x/passport-tv-login/h5/qrcode/auth"): type = .tv
        default: return nil
        }
        let parameter = type == .web ? "qrcode_key" : "auth_code"
        let values = (components.queryItems ?? []).filter { $0.name == parameter }.map { $0.value ?? "" }
        guard values.count == 1 else { return nil }
        let key = values[0]
        let ns = key as NSString
        let range = NSRange(location: 0, length: ns.length)
        guard keyRegex.firstMatch(in: key, range: range) != nil else { return nil }
        return BilibiliLoginQr(type: type, key: key, usesAccountPage: host == "account.bilibili.com")
    }
}
