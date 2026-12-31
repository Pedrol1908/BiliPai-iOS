import Foundation

/// 上游 LiveBiliPaiVisualPolicy.kt 的 Swift 对照：直播间首页/聊天输入/面板/播放器控件/徽章等视觉规格与颜色回退。
let LIVE_ROOM_COVER_ASPECT_RATIO: Float = 16.0 / 10.0

extension ProfileChromeColor {
    init(argb: UInt32) {
        let a = Float((argb >> 24) & 0xFF) / 255
        let r = Float((argb >> 16) & 0xFF) / 255
        let g = Float((argb >> 8) & 0xFF) / 255
        let b = Float(argb & 0xFF) / 255
        self.init(red: r, green: g, blue: b, alpha: a)
    }
}

enum LiveStatusPalette {
    static let mediaContent = ProfileChromeColor(argb: 0xFFFFFFFF)
    static let mediaScrim = ProfileChromeColor(argb: 0xFF000000)
    static let medalFallback = ProfileChromeColor(argb: 0xFFFF6699)
    static let adminName = ProfileChromeColor(argb: 0xFFFF7B92)
    static let reply = ProfileChromeColor(argb: 0xFF8FD5FF)
    static let guardGold = ProfileChromeColor(argb: 0xFFE6A23C)
    static let superChatFallback = ProfileChromeColor(argb: 0xFFDD5B6A)
    static let levelHigh = ProfileChromeColor(argb: 0xFFFF3333)
    static let levelMedium = ProfileChromeColor(argb: 0xFFFFAA33)
    static let levelLow = ProfileChromeColor(argb: 0xFF66CCFF)
    static let overlayNeutral = ProfileChromeColor(argb: 0xFFE0E0E0)
    static let inputContent = ProfileChromeColor(argb: 0xFFEEEEEE)
}

struct LiveBiliPaiHomeMetrics: Equatable {
    let safeSpaceDp: Int
    let cardSpaceDp: Int
    let cardRadiusDp: Int
    let coverAspectRatio: Float
    let followAvatarSizeDp: Int
    let followItemExtentDp: Int
}

struct LiveVisualSpec: Equatable {
    let homeMetrics: LiveBiliPaiHomeMetrics
    let roomCardDetailsMinHeightDp: Int
    let playerButtonTouchTargetDp: Int
    let playerButtonVisualSizeDp: Int
    let playerQualityDialogWidthDp: Int
    let emptyStateContainerSizeDp: Int
    let emptyStateIconSizeDp: Int
}

struct LiveChatInputVisualSpec: Equatable {
    let controlSizeDp: Int
    let inputFieldHeightDp: Int
    let iconSizeDp: Int
    let sendButtonSizeDp: Int
    let sendIconOffsetXDp: Int
    let sendIconOffsetYDp: Int
    let overlayMessageSpaceDp: Int
    let likeBadgeOffsetXDp: Int
    let likeBadgeOffsetYDp: Int
}

struct LiveSheetVisualSpec: Equatable {
    let emoticonListMaxHeightDp: Int
    let emoticonImageHeightDp: Int
    let contributionListMaxHeightDp: Int
}

struct LivePlayerControlVisualSpec: Equatable {
    let rowHeightDp: Int
    let iconSizeDp: Int
}

struct LiveBiliPaiChipColors: Equatable {
    let selectedContainerColor: ProfileChromeColor
    let selectedContentColor: ProfileChromeColor
    let unselectedContainerColor: ProfileChromeColor
    let unselectedContentColor: ProfileChromeColor
}

struct LiveBiliPaiChatBubbleTokens: Equatable {
    let cornerRadiusDp: Int
    let horizontalPaddingDp: Int
    let verticalPaddingDp: Int
    let fontSizeSp: Int
    let backgroundAlpha: Float
    let nameAlpha: Float
}

struct LiveBiliPaiRoomColorTokens: Equatable {
    let baseBackgroundColor: ProfileChromeColor
    let backdropImageAlpha: Float
    let inputContainerAlpha: Float
    let inputOverlayColor: ProfileChromeColor
    let inputContentColor: ProfileChromeColor
}

struct LiveCompactCapsuleChromeSpec: Equatable {
    var chipHorizontalPaddingDp: Int = 12
    var primaryHeightDp: Int = 40
}

struct LiveInteractionSegmentedControlSpec: Equatable {
    let horizontalPaddingDp: Int
    let verticalPaddingDp: Int
    let heightDp: Int
    let indicatorHeightDp: Int
    let labelFontSizeSp: Int
}

struct LandscapeLiveChatVisualSpec: Equatable {
    let headerFontSizeSp: Int
    let subtitleFontSizeSp: Int
    let medalFontSizeSp: Int
    let messageFontSizeSp: Int
    let horizontalPaddingDp: Int
    let verticalPaddingDp: Int
    let medalHorizontalPaddingDp: Int
    let medalVerticalPaddingDp: Float
}

struct LiveMedalBadgeVisualSpec: Equatable {
    var verticalPaddingDp: Float = 0.5
    var dividerWidthDp: Float = 0.5
    var heightDp: Int = 16
    var cornerRadiusDp: Int = 4
    var horizontalPaddingDp: Int = 4
    var fontSizeSp: Int = 10
}

enum LiveBiliPaiVisualPolicy {
    static func resolveLiveVisualSpec(tabPresentation: AppTopTabPresentation) -> LiveVisualSpec {
        let safeSpaceDp = 16
        let cardSpaceDp = 8
        let playerButtonVisualSizeDp = 30
        let roomCardDetailsMinHeightDp = 90
        return LiveVisualSpec(
            homeMetrics: LiveBiliPaiHomeMetrics(safeSpaceDp: safeSpaceDp, cardSpaceDp: cardSpaceDp, cardRadiusDp: 12, coverAspectRatio: LIVE_ROOM_COVER_ASPECT_RATIO, followAvatarSizeDp: 45, followItemExtentDp: 70),
            roomCardDetailsMinHeightDp: roomCardDetailsMinHeightDp,
            playerButtonTouchTargetDp: 48,
            playerButtonVisualSizeDp: playerButtonVisualSizeDp,
            playerQualityDialogWidthDp: 280,
            emptyStateContainerSizeDp: 64,
            emptyStateIconSizeDp: 28
        )
    }

    static func resolveLiveChatInputVisualSpec() -> LiveChatInputVisualSpec {
        LiveChatInputVisualSpec(controlSizeDp: 30, inputFieldHeightDp: 30, iconSizeDp: 20, sendButtonSizeDp: 30, sendIconOffsetXDp: -2, sendIconOffsetYDp: 2, overlayMessageSpaceDp: 10, likeBadgeOffsetXDp: 8, likeBadgeOffsetYDp: -6)
    }

    static func resolveLiveSheetVisualSpec() -> LiveSheetVisualSpec {
        LiveSheetVisualSpec(emoticonListMaxHeightDp: 420, emoticonImageHeightDp: 34, contributionListMaxHeightDp: 360)
    }

    static func resolveLivePlayerControlVisualSpec() -> LivePlayerControlVisualSpec {
        LivePlayerControlVisualSpec(rowHeightDp: 40, iconSizeDp: 14)
    }

    static func resolveLiveBiliPaiHomeMetrics() -> LiveBiliPaiHomeMetrics {
        resolveLiveVisualSpec(tabPresentation: .movingCapsule).homeMetrics
    }

    static func resolveLiveBiliPaiHomeMetrics(tabPresentation: AppTopTabPresentation) -> LiveBiliPaiHomeMetrics {
        resolveLiveVisualSpec(tabPresentation: tabPresentation).homeMetrics
    }

    static func resolveLiveBiliPaiGridColumns(widthDp: Int, isTabletLayout: Bool) -> Int {
        let contentWidth = max(widthDp - 24, 1)
        return max(Int(ceil(Double(max(contentWidth - 8, 1)) / 248.0)), 1)
    }

    static func resolveLiveBiliPaiChipColors(selectedContainer: ProfileChromeColor, selectedContent: ProfileChromeColor, unselectedContent: ProfileChromeColor) -> LiveBiliPaiChipColors {
        LiveBiliPaiChipColors(selectedContainerColor: selectedContainer, selectedContentColor: selectedContent, unselectedContainerColor: ProfileChromeColor(red: 0, green: 0, blue: 0, alpha: 0), unselectedContentColor: unselectedContent)
    }

    static func resolveLiveBiliPaiChatBubbleTokens(isOverlay: Bool, isDark: Bool) -> LiveBiliPaiChatBubbleTokens {
        let backgroundAlpha: Float = isOverlay ? 0.4 : 0.08
        let nameAlpha: Float = isOverlay ? 0.90 : 0.60
        return LiveBiliPaiChatBubbleTokens(cornerRadiusDp: 14, horizontalPaddingDp: 10, verticalPaddingDp: 4, fontSizeSp: 14, backgroundAlpha: backgroundAlpha, nameAlpha: nameAlpha)
    }

    static func shouldRenderLiveDanmaku(text: String, emoticonUrl: String?) -> Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || !(emoticonUrl ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    static func shouldRenderLiveDanmakuImageEmoticon(emoticonUrl: String?) -> Bool {
        !(emoticonUrl ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    static func shouldStopLivePlaybackOnRouteDispose(isChangingConfigurations: Bool) -> Bool { !isChangingConfigurations }

    static func resolveLiveInteractionSegmentedControlSpec(compactChrome: LiveCompactCapsuleChromeSpec) -> LiveInteractionSegmentedControlSpec {
        let height = max(compactChrome.primaryHeightDp, 1)
        return LiveInteractionSegmentedControlSpec(horizontalPaddingDp: compactChrome.chipHorizontalPaddingDp, verticalPaddingDp: 2, heightDp: height, indicatorHeightDp: max(1, Int((Float(height) * 0.78).rounded())), labelFontSizeSp: 14)
    }

    static func resolveLandscapeLiveChatVisualSpec() -> LandscapeLiveChatVisualSpec {
        LandscapeLiveChatVisualSpec(headerFontSizeSp: 13, subtitleFontSizeSp: 11, medalFontSizeSp: 9, messageFontSizeSp: 14, horizontalPaddingDp: 12, verticalPaddingDp: 10, medalHorizontalPaddingDp: 3, medalVerticalPaddingDp: 0.5)
    }

    static func resolveLiveMedalColor(_ colorInt: Int) -> ProfileChromeColor {
        colorInt != 0 ? ProfileChromeColor(argb: UInt32(bitPattern: Int32(truncatingIfNeeded: colorInt))) : LiveStatusPalette.medalFallback
    }

    static func resolveLiveSuperChatColor(_ colorInt: Int) -> ProfileChromeColor {
        colorInt != 0 ? ProfileChromeColor(argb: UInt32(bitPattern: Int32(truncatingIfNeeded: colorInt))) : LiveStatusPalette.superChatFallback
    }

    static func resolveLiveMedalBadgeVisualSpec() -> LiveMedalBadgeVisualSpec { LiveMedalBadgeVisualSpec() }

    static func resolveLiveLevelColor(level: Int) -> ProfileChromeColor {
        if level >= 40 { return LiveStatusPalette.levelHigh }
        if level >= 20 { return LiveStatusPalette.levelMedium }
        return LiveStatusPalette.levelLow
    }

    static func resolveLiveBiliPaiRoomColorTokens(inputOverlayColor: ProfileChromeColor = LiveStatusPalette.mediaContent, inputContentColor: ProfileChromeColor = LiveStatusPalette.inputContent) -> LiveBiliPaiRoomColorTokens {
        LiveBiliPaiRoomColorTokens(baseBackgroundColor: LiveStatusPalette.mediaScrim, backdropImageAlpha: 0.60, inputContainerAlpha: 0.10, inputOverlayColor: inputOverlayColor, inputContentColor: inputContentColor)
    }
}