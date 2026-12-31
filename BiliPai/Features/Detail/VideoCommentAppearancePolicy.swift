import Foundation

/// 上游 video/ui/components/VideoCommentAppearance.kt 的 Swift 对照：评论区配色派生、文字角色字号解析与阅读倍率。
struct VideoCommentRGBA: Equatable {
    var red: Double
    var green: Double
    var blue: Double
    var alpha: Double

    init(red: Double, green: Double, blue: Double, alpha: Double = 1) {
        self.red = red
        self.green = green
        self.blue = blue
        self.alpha = alpha
    }

    func withAlpha(_ value: Double) -> VideoCommentRGBA {
        VideoCommentRGBA(red: red, green: green, blue: blue, alpha: value)
    }

    static let black = VideoCommentRGBA(red: 0, green: 0, blue: 0)
    static let white = VideoCommentRGBA(red: 1, green: 1, blue: 1)
}

enum VideoCommentTextRole: Equatable {
    case author, metadata, body, action, actionCount, subReply
}

struct VideoCommentTypography: Equatable {
    var bodySmallFontSize: Double = 12
    var bodyMediumFontSize: Double = 14
    var labelSmallFontSize: Double = 11
    var labelMediumFontSize: Double = 12
    var labelSmallLineHeight: Double = 16
}

func resolveVideoCommentFontSize(typography: VideoCommentTypography, role: VideoCommentTextRole, readingFontSizeMultiplier: Float = 1.0) -> Double {
    switch role {
    case .author: return typography.bodySmallFontSize
    case .subReply, .body: return typography.bodyMediumFontSize * Double(readingFontSizeMultiplier)
    case .metadata, .actionCount: return typography.labelSmallFontSize
    case .action: return typography.labelMediumFontSize
    }
}

struct VideoCommentAppearance: Equatable {
    let panelColor: VideoCommentRGBA
    let dividerColor: VideoCommentRGBA
    let sectionDividerColor: VideoCommentRGBA
    let primaryTextColor: VideoCommentRGBA
    let secondaryTextColor: VideoCommentRGBA
    let accentColor: VideoCommentRGBA
    let actionTint: VideoCommentRGBA
    let sortTint: VideoCommentRGBA
    let auxiliaryTint: VideoCommentRGBA
    let placeholderColor: VideoCommentRGBA
    let composerHintBackgroundColor: VideoCommentRGBA
    let subReplyPreviewBackgroundColor: VideoCommentRGBA
    let toggleCheckedBackgroundColor: VideoCommentRGBA
    let toggleCheckedContentColor: VideoCommentRGBA
    let toggleUncheckedBackgroundColor: VideoCommentRGBA
    let toggleUncheckedContentColor: VideoCommentRGBA
}

func resolveVideoCommentAppearance(surfaceColor: VideoCommentRGBA, surfaceVariantColor: VideoCommentRGBA, surfaceContainerHighColor: VideoCommentRGBA, outlineVariantColor: VideoCommentRGBA, onSurfaceColor: VideoCommentRGBA, onSurfaceVariantColor: VideoCommentRGBA, primaryColor: VideoCommentRGBA, onPrimaryColor: VideoCommentRGBA) -> VideoCommentAppearance {
    VideoCommentAppearance(
        panelColor: surfaceColor,
        dividerColor: outlineVariantColor,
        sectionDividerColor: surfaceContainerHighColor,
        primaryTextColor: onSurfaceColor,
        secondaryTextColor: onSurfaceVariantColor,
        accentColor: primaryColor,
        actionTint: onSurfaceVariantColor,
        sortTint: primaryColor.withAlpha(0.86),
        auxiliaryTint: primaryColor.withAlpha(0.72),
        placeholderColor: surfaceVariantColor,
        composerHintBackgroundColor: surfaceVariantColor.withAlpha(0.40),
        subReplyPreviewBackgroundColor: surfaceContainerHighColor.withAlpha(0.68),
        toggleCheckedBackgroundColor: primaryColor,
        toggleCheckedContentColor: onPrimaryColor,
        toggleUncheckedBackgroundColor: surfaceVariantColor.withAlpha(0.50),
        toggleUncheckedContentColor: onSurfaceVariantColor
    )
}