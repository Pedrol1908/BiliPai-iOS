import Foundation

/// 上游 video/ui/overlay/PiliCdnService.kt 的 Swift 对照：CDN 线路选择统一委托给播放 CDN 偏好，不维护第二套枚举与重写逻辑。
enum PlaybackCdnPreference: String, CaseIterable, Equatable {
    case auto = "AUTO", stable = "STABLE", fastest = "FASTEST", primaryOnly = "PRIMARY_ONLY"
}

/// 根据偏好选择 URL：主线路优先/自动保持原顺序，稳定优先跳过明显风险域名，最快优先在已知延迟最低者中选。
func selectPiliCdnUrl(urls: [String], preference: PlaybackCdnPreference, latencyByUrl: [String: Int64] = [:]) -> String {
    let valid = urls.filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    guard !valid.isEmpty else { return "" }
    switch preference {
    case .auto, .primaryOnly: return valid[0]
    case .stable:
        return valid.first { !isRiskyCdnUrl($0) } ?? valid[0]
    case .fastest:
        return valid.min { (latencyByUrl[$0] ?? Int64.max) < (latencyByUrl[$1] ?? Int64.max) } ?? valid[0]
    }
}