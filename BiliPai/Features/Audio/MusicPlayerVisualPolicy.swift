import Foundation

/// 上游 MusicPlayerVisualPolicy.kt 的 Swift 对照：音乐播放器分页/播放模式图标/歌词聚焦/液态玻璃与封面流变换。
enum MusicPlayMode: Equatable {
    case sequential, shuffle, repeatOne, repeatAll
}

enum MusicRepeatGlyph: Equatable {
    case off, one, all
}

struct MusicLyricFocusStyle: Equatable {
    let blurRadiusDp: Int
    let alphaPercent: Int
}

struct MusicSecondaryTransportState: Equatable {
    let shuffleEnabled: Bool
    let repeatGlyph: MusicRepeatGlyph
}

let APPLE_MUSIC_COVER_SCALE: Float = 1
let APPLE_MUSIC_COVER_SCALE_PLAYING: Float = 1
let APPLE_MUSIC_COVER_SCALE_PAUSED: Float = 0.88
let APPLE_MUSIC_COVER_MOTION_STIFFNESS: Float = 180
let APPLE_MUSIC_COVER_CORNER_RADIUS_DP = 20
let APPLE_MUSIC_CARD_CORNER_RADIUS_DP = 18
let APPLE_MUSIC_COVER_SHADOW_ELEVATION_DP: Float = 16

enum MusicPlayerVisualPolicy {
    static func resolveMusicPagerIndicatorPosition(currentPage: Int, currentPageOffsetFraction: Float) -> Float {
        min(max(Float(currentPage) + currentPageOffsetFraction, 0), 1)
    }

    static func resolveMusicPlayModeIndex(_ mode: MusicPlayMode) -> Int {
        switch mode { case .sequential: return 0; case .shuffle: return 1; case .repeatOne: return 2; case .repeatAll: return 3 }
    }

    static func resolveMusicPlayMode(index: Int) -> MusicPlayMode {
        switch index { case 1: return .shuffle; case 2: return .repeatOne; case 3: return .repeatAll; default: return .sequential }
    }

    static func resolveMusicRepeatGlyph(mode: MusicPlayMode) -> MusicRepeatGlyph {
        switch mode { case .repeatOne: return .one; case .repeatAll, .shuffle: return .all; case .sequential: return .off }
    }

    static func resolveMusicSecondaryTransport(mode: MusicPlayMode, shuffleEnabled: Bool? = nil) -> MusicSecondaryTransportState {
        let enabled = (shuffleEnabled ?? (mode == .shuffle)) || mode == .shuffle
        return MusicSecondaryTransportState(shuffleEnabled: enabled, repeatGlyph: resolveMusicRepeatGlyph(mode: mode))
    }

    static func resolvePlayModeAfterShuffleToggle(_ mode: MusicPlayMode) -> MusicPlayMode {
        mode == .shuffle ? .sequential : .shuffle
    }

    static func resolvePlayModeAfterRepeatToggle(_ mode: MusicPlayMode) -> MusicPlayMode {
        switch mode { case .sequential, .shuffle: return .repeatOne; case .repeatOne: return .repeatAll; case .repeatAll: return .sequential }
    }

    static func resolveRepeatModeAfterToggle(_ mode: MusicPlayMode) -> MusicPlayMode {
        resolvePlayModeAfterRepeatToggle(mode == .shuffle ? .repeatAll : mode)
    }

    static func resolveMusicLyricsBlurEnabled(sdkInt: Int, effectsEnabled: Bool, reduceMotion: Bool, lowBlurBudgetForced: Bool = false) -> Bool {
        sdkInt >= 31 && effectsEnabled && !reduceMotion && !lowBlurBudgetForced
    }

    static func resolveMusicLyricFocusStyle(lineIndex: Int, currentIndex: Int, blurEnabled: Bool, immersive: Bool = false) -> MusicLyricFocusStyle {
        let distance = abs(lineIndex - currentIndex)
        let alphaPercent: Int
        if immersive {
            switch distance { case 0: alphaPercent = 100; case 1: alphaPercent = 48; case 2: alphaPercent = 28; default: alphaPercent = 14 }
        } else {
            switch distance { case 0: alphaPercent = 100; case 1: alphaPercent = 62; case 2: alphaPercent = 40; default: alphaPercent = 20 }
        }
        let blurRadiusDp: Int
        if !blurEnabled { blurRadiusDp = 0 }
        else if immersive {
            switch distance { case 0: blurRadiusDp = 0; case 1: blurRadiusDp = 0; case 2: blurRadiusDp = 2; default: blurRadiusDp = 5 }
        } else {
            switch distance { case 0: blurRadiusDp = 0; case 1: blurRadiusDp = 1; case 2: blurRadiusDp = 3; default: blurRadiusDp = 7 }
        }
        return MusicLyricFocusStyle(blurRadiusDp: blurRadiusDp, alphaPercent: alphaPercent)
    }

    static func resolveMusicLyricFocusFraction(immersive: Bool) -> Float { immersive ? 0.38 : 0.30 }

    static func resolveMusicLiquidGlassEnabled(sdkInt: Int, effectsEnabled: Bool, isAppInBackground: Bool, reduceMotion: Bool) -> Bool {
        effectsEnabled && sdkInt >= 33 && !isAppInBackground && !reduceMotion
    }

    static func resolveMusicCoverFlowItemEntranceProgress(overallProgress: Float, distanceFromCenter: Float) -> Float {
        let delayFraction = min(max(distanceFromCenter, 0) * 0.16, 0.32)
        return min(max((min(max(overallProgress, 0), 1) - delayFraction) / (1 - delayFraction), 0), 1)
    }

    static func resolveMusicCoverFlowShadowEntranceProgress(overallProgress: Float) -> Float {
        min(max((min(max(overallProgress, 0), 1) - 0.58) / 0.42, 0), 1)
    }

    static func resolveAppleMusicCoverScale(isPlaying: Bool = true, reduceMotion: Bool = false) -> Float {
        isPlaying ? APPLE_MUSIC_COVER_SCALE_PLAYING : APPLE_MUSIC_COVER_SCALE_PAUSED
    }

    static func resolveAppleMusicCoverShadowElevation(playbackProgress: Float) -> Float {
        let progress = min(max(playbackProgress, 0), 1)
        return APPLE_MUSIC_COVER_SHADOW_ELEVATION_DP * (0.72 + 0.28 * progress)
    }

    static func resolveMusicCoverFlowItemAlpha(distanceFromCenter: Float) -> Float {
        let distance = max(distanceFromCenter, 0)
        if distance <= 2 { return 1 - distance * 0.18 }
        return min(max(3 - distance, 0), 1) * 0.64
    }
}