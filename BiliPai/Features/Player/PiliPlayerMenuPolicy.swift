import Foundation

/// 上游 PiliPlayerMenuPolicy.kt 的 Swift 对照：编码偏好、音量放大、可编辑 URL 与播放身份匹配。
enum PiliPlayerMenuPolicy {
    static func resolveCodecPreferenceOptions(streamCodecIds: [String]) -> [String] {
        var options = ["avc1", "hev1", "av01"]
        for codec in streamCodecIds {
            let family = codec.lowercased().split(separator: ".").first.map(String.init) ?? ""
            if !family.isEmpty && !options.contains(family) { options.append(family) }
        }
        return options
    }

    static func normalizePlayerAmplification(_ value: Float) -> Float {
        guard value.isFinite else { return 1 }
        return ((min(max(value, 1), 3) * 20).rounded()) / 20
    }

    static func playerAmplificationMillibels(_ value: Float) -> Int {
        Int((2000.0 * log10(Double(normalizePlayerAmplification(value)))).rounded())
    }

    static func isEditablePlaybackURL(_ value: String, allowEmpty: Bool = false) -> Bool {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return allowEmpty }
        guard let components = URLComponents(string: trimmed),
              let scheme = components.scheme?.lowercased(), scheme == "https" || scheme == "http",
              let host = components.host, !host.isEmpty else { return false }
        return true
    }

    static func matchesPlaybackIdentity(expectedBvid: String, expectedCid: Int64, currentBvid: String, currentCid: Int64) -> Bool {
        expectedBvid == currentBvid && expectedCid == currentCid
    }
}