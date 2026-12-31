import Foundation

/// 上游 tile/QuickSettingsTilePolicy.kt 的 Swift 对照：音频/无痕快捷开关的展示状态、副标题与内容描述。
struct QuickSettingsTilePresentation: Equatable {
    let state: Int
    let subtitle: String
    let contentDescription: String
}

enum QuickSettingsTilePolicy {
    static let tileStateInactive = 1
    static let tileStateActive = 2
    private static let playerStateIdle = 1
    private static let playerStateEnded = 4

    /// 播完（STATE_ENDED）或空闲（STATE_IDLE）不再视为正在播放。
    static func isAudioTileControllerActivelyPlaying(playWhenReady: Bool, playbackState: Int, hasCurrentMediaItem: Bool) -> Bool {
        playWhenReady && hasCurrentMediaItem && playbackState != playerStateEnded && playbackState != playerStateIdle
    }

    private static func cleanTitle(_ value: String?) -> String? {
        guard let value else { return nil }
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }

    static func resolveAudioTilePresentation(isPlaying: Bool, activeTitle: String?, savedTitle: String?, libraryProtected: Bool, playingFallbackSubtitle: String, emptySubtitle: String, lockedSubtitle: String, tileLabel: String) -> QuickSettingsTilePresentation {
        let cleanActive = cleanTitle(activeTitle)
        let cleanSaved = cleanTitle(savedTitle)
        if isPlaying {
            let subtitle = cleanActive ?? playingFallbackSubtitle
            return QuickSettingsTilePresentation(state: tileStateActive, subtitle: subtitle, contentDescription: "\(tileLabel) · \(subtitle)")
        }
        if let cleanActive {
            return QuickSettingsTilePresentation(state: tileStateInactive, subtitle: cleanActive, contentDescription: "\(tileLabel) · \(cleanActive)")
        }
        if libraryProtected {
            return QuickSettingsTilePresentation(state: tileStateInactive, subtitle: lockedSubtitle, contentDescription: "\(tileLabel) · \(lockedSubtitle)")
        }
        if let cleanSaved {
            return QuickSettingsTilePresentation(state: tileStateInactive, subtitle: cleanSaved, contentDescription: "\(tileLabel) · \(cleanSaved)")
        }
        return QuickSettingsTilePresentation(state: tileStateInactive, subtitle: emptySubtitle, contentDescription: "\(tileLabel) · \(emptySubtitle)")
    }

    static func resolveIncognitoTilePresentation(enabled: Bool, tileLabel: String, onSubtitle: String, offSubtitle: String) -> QuickSettingsTilePresentation {
        let subtitle = enabled ? onSubtitle : offSubtitle
        return QuickSettingsTilePresentation(state: enabled ? tileStateActive : tileStateInactive, subtitle: subtitle, contentDescription: "\(tileLabel) · \(subtitle)")
    }
}