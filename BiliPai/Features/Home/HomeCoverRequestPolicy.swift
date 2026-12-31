import Foundation

/// 上游 HomeCoverRequestPolicy.kt 的 Swift 对照：4:3 官方封面优先、32px 桶宽封面请求规格与缓存键后缀。
struct HomeCoverInput: Equatable { let url: String; let pic43: String; let bvid: String }
struct HomeCoverRequestSpec: Equatable {
    let widthPx: Int
    let heightPx: Int
    var preferOfficial43Cover: Bool = false
    var crop: Bool = true
    var cacheKeySuffix: String { crop ? "source_\(widthPx)x\(heightPx)" : "source_full_\(widthPx)x\(heightPx)" }
    func resolveURL(_ raw: String?) -> String? {
        guard let raw, !raw.isEmpty else { return raw }
        let separator = raw.contains("?") ? "&" : "?"
        return "\(raw)\(separator)imageView2/1/w/\(widthPx)/h/\(heightPx)\(crop ? "/1c" : "")"
    }
}

enum HomeCoverRequestPolicy {
    static let officialCoverAspectRatio: Float = 4.0 / 3.0
    static let fullCoverAspectRatio: Float = 16.0 / 9.0

    static func isOfficialFourByThreeCoverRatio(_ coverAspectRatio: Float) -> Bool {
        abs(coverAspectRatio - officialCoverAspectRatio) < 0.01
    }

    static func resolvePreferredCoverURL(_ input: HomeCoverInput, preferOfficial43: Bool) -> String {
        preferOfficial43 && !input.pic43.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? input.pic43 : input.url
    }

    static func resolveHomeCoverRequestSpec(cardWidthDp: Float, density: Float, useLowQualityCover: Bool, coverAspectRatio: Float) -> HomeCoverRequestSpec {
        let widthPx: Int
        if useLowQualityCover { widthPx = 240 }
        else {
            let sampled = Int(ceil(max(cardWidthDp, 0) * max(density, 0)))
            widthPx = min(max(((sampled + 31) / 32) * 32, 64), 1280)
        }
        let ratio = coverAspectRatio > 0 ? coverAspectRatio : fullCoverAspectRatio
        let heightPx = Int((Float(widthPx) / ratio).rounded())
        return HomeCoverRequestSpec(widthPx: widthPx, heightPx: heightPx, preferOfficial43Cover: isOfficialFourByThreeCoverRatio(coverAspectRatio), crop: coverAspectRatio != fullCoverAspectRatio)
    }
}