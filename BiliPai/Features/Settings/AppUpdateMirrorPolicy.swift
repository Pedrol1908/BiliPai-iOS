import Foundation

/// 上游 AppUpdateMirrorPolicy.kt 的 Swift 对照：更新镜像前缀归一化、资产 URL 镜像拼接与 SHA-256 校验。
enum AppUpdateMirrorSource: Equatable {
    case official, custom
}

struct AppUpdateMirrorPreference: Equatable {
    var source: AppUpdateMirrorSource = .official
    var customPrefix: String = ""
}

enum AppUpdateMirrorPolicy {
    static func normalizeAppUpdateMirrorPrefix(_ value: String) -> String? {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return nil }
        let lower = trimmed.lowercased()
        if !lower.hasPrefix("http://") && !lower.hasPrefix("https://") { return nil }
        return trimmed.hasSuffix("/") ? trimmed : trimmed + "/"
    }

    static func resolveAppUpdateMirrorUrl(source: AppUpdateMirrorSource, customPrefix: String, assetUrl: String) -> String? {
        if !assetUrl.hasPrefix("https://github.com/jay3-yy/BiliPai/releases/download/") { return nil }
        switch source {
        case .official: return nil
        case .custom:
            guard let prefix = normalizeAppUpdateMirrorPrefix(customPrefix) else { return nil }
            return prefix + assetUrl
        }
    }

    static func resolvePrimaryAppUpdateMirrorUrl(mirrorEnabled: Bool, source: AppUpdateMirrorSource, customPrefix: String, assetUrl: String, expectedSha256: String?) -> String? {
        if !mirrorEnabled || !isAppUpdateSha256(expectedSha256) { return nil }
        return resolveAppUpdateMirrorUrl(source: source, customPrefix: customPrefix, assetUrl: assetUrl)
    }

    static func resolveGithubMirrorEnabledSubtitle(enabled: Bool) -> String {
        enabled ? "优先通过镜像加速更新、装扮与壁纸归档等 GitHub 资源，失败时自动回退直连" : "关闭后直连 GitHub；开启后可加速更新、装扮与壁纸归档等资源"
    }

    static func isAppUpdateSha256(_ value: String?) -> Bool {
        guard let value = value, value.count == 64 else { return false }
        return value.allSatisfy { $0.isHexDigit }
    }
}