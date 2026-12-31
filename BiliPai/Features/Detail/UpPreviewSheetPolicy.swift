import Foundation

/// 上游 UpPreviewSheetPolicy.kt 的 Swift 对照：UP 半屏表面色/统计文本/视频点击/拖动关闭/可见进度与评论/UP 预览联合扩张。
struct UpPreviewColorScheme: Equatable {
    var surface: ProfileChromeColor
    var surfaceContainerHigh: ProfileChromeColor
    var surfaceVariant: ProfileChromeColor
    var onSurface: ProfileChromeColor
    var onSurfaceVariant: ProfileChromeColor
    var primary: ProfileChromeColor
    var onPrimary: ProfileChromeColor
    var outlineVariant: ProfileChromeColor
}

struct UpPreviewSheetSurfaceColors: Equatable {
    let sheetColor: ProfileChromeColor
    let scrimColor: ProfileChromeColor
    let handleColor: ProfileChromeColor
    let titleColor: ProfileChromeColor
    let supportingColor: ProfileChromeColor
    let followFillColor: ProfileChromeColor
    let followContentColor: ProfileChromeColor
    let followingFillColor: ProfileChromeColor
    let followingContentColor: ProfileChromeColor
    let dividerColor: ProfileChromeColor
    let coverPlaceholderColor: ProfileChromeColor
}

struct UpPreviewVideoItem: Equatable {
    let bvid: String
    let title: String
    let coverUrl: String
    let playCount: Int
    let durationText: String
    let createdAtSeconds: Int64
    var statusLabels: [String] = []
}

struct PortraitOverlaySheetExpansion: Equatable {
    let progress: Float
    let sheetHeightFraction: Float
}

let UP_PREVIEW_SHEET_HEIGHT_FRACTION: Float = 0.64

enum UpPreviewSheetPolicy {
    private static func luminance(_ color: ProfileChromeColor) -> Float {
        func linear(_ value: Float) -> Float {
            let v = min(max(value, 0), 1)
            return v <= 0.04045 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * linear(color.red) + 0.7152 * linear(color.green) + 0.0722 * linear(color.blue)
    }

    static func resolveUpPreviewSheetSurfaceColors(colorScheme: UpPreviewColorScheme) -> UpPreviewSheetSurfaceColors {
        let isDark = luminance(colorScheme.surface) < 0.5
        return UpPreviewSheetSurfaceColors(
            sheetColor: isDark ? colorScheme.surfaceContainerHigh : colorScheme.surface,
            scrimColor: ProfileChromeColor.black.withAlpha(isDark ? 0.55 : 0.4),
            handleColor: colorScheme.onSurfaceVariant.withAlpha(0.35),
            titleColor: colorScheme.onSurface,
            supportingColor: colorScheme.onSurfaceVariant.withAlpha(isDark ? 0.82 : 0.75),
            followFillColor: colorScheme.primary,
            followContentColor: colorScheme.onPrimary,
            followingFillColor: isDark ? colorScheme.surfaceVariant : colorScheme.surfaceContainerHigh,
            followingContentColor: colorScheme.onSurfaceVariant,
            dividerColor: colorScheme.outlineVariant.withAlpha(isDark ? 0.5 : 0.65),
            coverPlaceholderColor: colorScheme.surfaceVariant
        )
    }

    static func formatUpPreviewStat(count: Int?, statFormatter: (Int64) -> String = { String($0) }) -> String {
        guard let count, count >= 0 else { return "—" }
        return formatUpPreviewCount(count: count, statFormatter: statFormatter)
    }

    static func formatUpPreviewCount(count: Int, statFormatter: (Int64) -> String = { String($0) }) -> String {
        statFormatter(Int64(count))
    }

    static func resolveUpPreviewVideoClickTarget(bvid: String, cid: Int64 = 0) -> (String, Int64)? {
        let normalized = bvid.trimmingCharacters(in: .whitespacesAndNewlines)
        if normalized.isEmpty { return nil }
        return (normalized, max(cid, 0))
    }

    static func shouldDismissUpPreviewSheet(dragOffsetPx: Float, velocityYPxPerSecond: Float, dismissThresholdPx: Float) -> Bool {
        if dragOffsetPx <= 0 || dismissThresholdPx <= 0 { return false }
        return dragOffsetPx >= dismissThresholdPx || velocityYPxPerSecond >= 1200
    }

    static func resolveUpPreviewSheetVisibilityProgress(hostVisible: Bool, hostVisibilityProgress: Float, sheetDragOffsetPx: Float, sheetHeightPx: Float) -> Float {
        if !hostVisible && hostVisibilityProgress <= 0.001 { return 0 }
        let host = min(max(hostVisibilityProgress, 0), 1)
        if sheetHeightPx <= 0 { return host }
        let dragProgress = min(max(1 - (max(sheetDragOffsetPx, 0) / sheetHeightPx), 0), 1)
        if dragProgress <= 0.001 { return 0 }
        if dragProgress + 0.001 >= host { return host }
        return min(max(host * dragProgress, 0), 1)
    }

    static func resolvePortraitOverlaySheetExpansion(commentVisibilityProgress: Float, upPreviewVisibilityProgress: Float, commentSheetHeightFraction: Float, upPreviewSheetHeightFraction: Float = UP_PREVIEW_SHEET_HEIGHT_FRACTION) -> PortraitOverlaySheetExpansion {
        let comment = min(max(commentVisibilityProgress, 0), 1)
        let upPreview = min(max(upPreviewVisibilityProgress, 0), 1)
        let progress = max(comment, upPreview)
        let sheetHeightFraction: Float
        if progress <= 0.001 { sheetHeightFraction = commentSheetHeightFraction }
        else if upPreview >= comment { sheetHeightFraction = upPreviewSheetHeightFraction }
        else { sheetHeightFraction = commentSheetHeightFraction }
        return PortraitOverlaySheetExpansion(progress: progress, sheetHeightFraction: min(max(sheetHeightFraction, 0), 1))
    }
}