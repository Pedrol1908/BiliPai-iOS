import Foundation

/// 上游 AppUpdateAssetSelectionPolicy.kt 的 Swift 对照：APK 资产优先级选择与 SHA-256 期望值解析。
struct AppUpdateAsset: Equatable {
    var name: String = ""
    var sizeBytes: Int64 = 0
    var isApk: Bool = false
    var sha256Digest: String?
}

struct AppReleaseArtifact: Equatable {
    var name: String = ""
    var sha256: String = ""
}

struct AppReleaseBuildMetadata: Equatable {
    var artifacts: [AppReleaseArtifact] = []
}

enum AppUpdateAssetSelectionPolicy {
    private static func assetScore(_ asset: AppUpdateAsset) -> Int {
        let lowercaseName = asset.name.lowercased()
        if lowercaseName.contains("arm64") || lowercaseName.contains("x86") { return 1 }
        return 0
    }

    static func selectPreferredAppUpdateAsset(assets: [AppUpdateAsset]) -> AppUpdateAsset? {
        assets.filter { $0.isApk }.sorted { lhs, rhs in
            let ls = assetScore(lhs)
            let rs = assetScore(rhs)
            if ls != rs { return ls < rs }
            return lhs.sizeBytes > rhs.sizeBytes
        }.first
    }

    static func resolveAppUpdateExpectedSha256(asset: AppUpdateAsset, buildMetadata: AppReleaseBuildMetadata?) -> String? {
        if let digest = asset.sha256Digest { return digest }
        guard let artifact = buildMetadata?.artifacts.first(where: { $0.name.caseInsensitiveCompare(asset.name) == .orderedSame }) else { return nil }
        let trimmed = artifact.sha256.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}