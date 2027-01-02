import Foundation

/// 上游 settings/update/AppUpdateChecker.kt 的 Swift 对照：应用更新检查（Release API、6/8/15s 超时、APK/元数据资产识别、build 版本号优先与预发布过滤）。
let APP_UPDATE_RELEASES_API = "https://api.github.com/repos/jay3-yy/BiliPai/releases"
let APP_UPDATE_CONNECT_TIMEOUT_MS: Int64 = 6000
let APP_UPDATE_READ_TIMEOUT_MS: Int64 = 8000
let APP_UPDATE_CALL_TIMEOUT_MS: Int64 = 15000

struct AppUpdateAssetSpec: Equatable {
    var name: String
    var downloadUrl: String
    var sizeBytes: Int64
    var contentType: String
    var digest: String
}

func isAppUpdateApkAsset(name: String, contentType: String) -> Bool {
    name.lowercased().hasSuffix(".apk") || contentType.lowercased() == "application/vnd.android.package-archive"
}

func isAppUpdateMetadataAsset(name: String, kind: String) -> Bool {
    let lower = name.lowercased()
    return lower == kind || lower.hasSuffix("-\(kind)")
}

func extractAppUpdateSha256Digest(_ digest: String) -> String? {
    guard digest.lowercased().hasPrefix("sha256:") else { return nil }
    let value = String(digest.dropFirst("sha256:".count)).trimmingCharacters(in: .whitespacesAndNewlines)
    return value.isEmpty ? nil : value
}

func normalizeAppVersionTag(_ version: String) -> String {
    var value = version.trimmingCharacters(in: .whitespacesAndNewlines)
    if value.hasPrefix("v") || value.hasPrefix("V") { value.removeFirst() }
    return value
}

func parseAppVersionParts(_ version: String) -> [Int] {
    normalizeAppVersionTag(version).split(separator: ".").compactMap { part in
        let digits = part.prefix(while: { $0.isNumber })
        return digits.isEmpty ? nil : Int(digits)
    }
}

func isAppPrereleaseVersion(_ version: String) -> Bool {
    let lower = normalizeAppVersionTag(version).lowercased()
    return lower.contains("alpha") || lower.contains("beta") || lower.contains("rc")
}

func isRemoteAppVersionNewer(localVersion: String, remoteVersion: String) -> Bool {
    let local = parseAppVersionParts(localVersion)
    let remote = parseAppVersionParts(remoteVersion)
    let count = max(local.count, remote.count)
    for index in 0..<count {
        let l = index < local.count ? local[index] : 0
        let r = index < remote.count ? remote[index] : 0
        if r != l { return r > l }
    }
    return false
}

func shouldOfferAppUpdate(currentVersion: String, currentVersionCode: Int, latestVersion: String, remoteVersionCode: Int) -> Bool {
    if currentVersionCode > 0 && remoteVersionCode > 0 { return remoteVersionCode > currentVersionCode }
    let currentEpoch = parseAppVersionParts(currentVersion).first
    let latestEpoch = parseAppVersionParts(latestVersion).first
    return currentEpoch != nil && currentEpoch == latestEpoch && isRemoteAppVersionNewer(localVersion: currentVersion, remoteVersion: latestVersion)
}

struct AppUpdateCheckResultSpec: Equatable {
    var isUpdateAvailable: Bool
    var currentVersion: String
    var latestVersion: String
    var message: String
    var releaseIsImmutable: Bool
    var hasBuildMetadata: Bool
    var hasVerificationMetadata: Bool
}

func resolveAppUpdateCheckResultSpec(currentVersion: String, currentVersionCode: Int, latestVersion: String, remoteVersionCode: Int, hasBuildMetadata: Bool, hasVerificationMetadata: Bool, releaseIsImmutable: Bool) -> AppUpdateCheckResultSpec {
    let latest = normalizeAppVersionTag(latestVersion)
    let available = !latest.isEmpty && shouldOfferAppUpdate(currentVersion: currentVersion, currentVersionCode: currentVersionCode, latestVersion: latest, remoteVersionCode: remoteVersionCode)
    return AppUpdateCheckResultSpec(isUpdateAvailable: available, currentVersion: normalizeAppVersionTag(currentVersion), latestVersion: latest, message: available ? "发现新版本 v\(latest)" : "已是最新版本", releaseIsImmutable: releaseIsImmutable, hasBuildMetadata: hasBuildMetadata, hasVerificationMetadata: hasVerificationMetadata)
}