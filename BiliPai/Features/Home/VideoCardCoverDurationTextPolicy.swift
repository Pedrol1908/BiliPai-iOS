import Foundation

/// 上游 home/components/cards/VideoCardCoverDurationText.kt 的 Swift 对照：封面时长叠字样式（白字+柔和阴影，无黑底胶囊）。
struct VideoCardCoverDurationStyle: Equatable {
    var textColorHex: UInt32 = 0xFFFFFF
    var shadowOpacity: Float = 0.55
    var shadowRadius: Float = 2
    var fontWeight: String = "medium"
    var maxLines: Int = 1
    var usesCapsuleBackground: Bool = false
    var tapToCopyEnabled: Bool = false
}

func resolveVideoCardCoverDurationStyle() -> VideoCardCoverDurationStyle {
    VideoCardCoverDurationStyle()
}

func resolveVideoCardCoverDurationText(_ durationText: String) -> String? {
    let trimmed = durationText.trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty ? nil : trimmed
}