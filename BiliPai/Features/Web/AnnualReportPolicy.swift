import Foundation

/// 上游 AnnualReportPolicy.kt 的 Swift 对照：年度报告活动期、URL 白名单、会话匹配与内嵌文档。
enum AnnualReportPolicy {
    static let invite = "annual_report_2026"
    static let reportURLString = "https://www.bilibili.com/blackboard/era/tm2026.html?navhide=1&disable_resize_refresh=1"

    static var reportURL: URL? { URL(string: reportURLString) }

    static func isAvailable(on date: Date = Date(), calendar: Calendar = .current) -> Bool {
        guard let start = calendar.date(from: DateComponents(year: 2026, month: 12, day: 18)),
              let end = calendar.date(from: DateComponents(year: 2027, month: 1, day: 31)) else { return false }
        let day = calendar.startOfDay(for: date)
        return day >= start && day <= end
    }

    static func isAnnualReportURL(_ raw: String) -> Bool {
        guard let components = URLComponents(string: raw.trimmingCharacters(in: .whitespacesAndNewlines)),
              components.scheme?.lowercased() == "https",
              components.host?.lowercased() == "www.bilibili.com",
              components.user == nil,
              components.port == nil || components.port == 443 else { return false }
        return components.path == "/blackboard/era/tm2026.html"
    }

    static func isAnnualReportChildURL(_ raw: String) -> Bool {
        guard let components = URLComponents(string: raw.trimmingCharacters(in: .whitespacesAndNewlines)),
              components.scheme?.lowercased() == "https",
              components.user == nil,
              components.port == nil || components.port == 443 else { return false }
        return WebViewNavigationPolicy.isBilibiliWebHost(components.host)
    }

    static func reportSessionMatches(expectedMid: Int64, expectedGeneration: Int64, currentMid: Int64?, currentGeneration: Int64) -> Bool {
        expectedMid > 0 && expectedMid == currentMid && expectedGeneration == currentGeneration
    }

    static func annualReportDocument() -> String {
        let escapedURL = reportURLString.replacingOccurrences(of: "&", with: "&amp;")
        return [
            "<!doctype html><html><head>",
            "<meta name=\"viewport\" content=\"width=device-width,initial-scale=1\">",
            "<meta http-equiv=\"Content-Security-Policy\" content=\"default-src 'none'; style-src 'unsafe-inline'; frame-src https://www.bilibili.com\">",
            "<style>html,body{margin:0;height:100%;overflow:hidden;background:#121212}iframe{display:block;margin:auto;width:min(100%,max(56.25vh,320px));height:100%;border:0}</style></head><body>",
            "<iframe title=\"Bilibili 2026\" allow=\"autoplay; fullscreen\" sandbox=\"allow-scripts allow-same-origin allow-forms allow-popups\" src=\"\(escapedURL)\"></iframe>",
            "</body></html>"
        ].joined()
    }
}
