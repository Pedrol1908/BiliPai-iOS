import Foundation

/// 上游 MessageGlassSurfacePolicy.kt 的 Swift 对照：消息气泡/分享卡片最大宽度、玻璃 Y 比例与回退颜色。
struct MessageGlassColor: Equatable {
    var argb: UInt32 = 0
}

struct MessageGlassDrawSpec: Equatable {
    let containerColor: MessageGlassColor
    let borderColor: MessageGlassColor
    let wallpaperTintApplied: Bool
}

enum MessageGlassSurfacePolicy {
    private static let bubbleWidthFraction: Float = 0.84
    private static let bubbleMaxWidth: Float = 420
    private static let shareCardWidthFraction: Float = 0.68
    private static let shareCardMaxWidth: Float = 268

    static func resolveMessageBubbleMaxWidth(availableWidth: Float) -> Float {
        if availableWidth <= 0 { return 0 }
        return min(availableWidth * bubbleWidthFraction, bubbleMaxWidth)
    }

    static func resolveMessageShareCardMaxWidth(availableWidth: Float) -> Float {
        if availableWidth <= 0 { return 0 }
        return min(availableWidth * shareCardWidthFraction, shareCardMaxWidth)
    }

    static func resolveMessageGlassYFraction(positionY: Float, screenHeightPx: Float) -> Float {
        if !positionY.isFinite || !screenHeightPx.isFinite || screenHeightPx <= 0 { return 0.5 }
        return min(max(positionY / screenHeightPx, 0), 1)
    }

    static func resolveMessageBubbleFallbackContainerColor(isOwnMessage: Bool, primary: MessageGlassColor, surfaceVariant: MessageGlassColor) -> MessageGlassColor {
        isOwnMessage ? primary : surfaceVariant
    }

    static func resolveMessageBubbleFallbackContentColor(isOwnMessage: Bool, onPrimary: MessageGlassColor, onSurfaceVariant: MessageGlassColor) -> MessageGlassColor {
        isOwnMessage ? onPrimary : onSurfaceVariant
    }

    static func resolveMessageGlassDrawSpec(wallpaperPalette: String?, yFraction: Float, isDarkTheme: Bool, defaultContainerColor: MessageGlassColor, defaultBorderColor: MessageGlassColor, wallpaperVisible: Bool, dynamicTintEnabled: Bool) -> MessageGlassDrawSpec {
        MessageGlassDrawSpec(containerColor: defaultContainerColor, borderColor: defaultBorderColor, wallpaperTintApplied: wallpaperVisible && dynamicTintEnabled)
    }
}