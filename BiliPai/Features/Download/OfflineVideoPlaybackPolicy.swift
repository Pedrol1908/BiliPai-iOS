import Foundation

/// 上游 OfflineVideoPlaybackPolicy.kt 的 Swift 对照：离线播放横竖屏方向、seek 后恢复播放、进度持久化与弹幕控制可见性。
enum OfflineRequestedOrientationMode: Equatable {
    case unspecified, sensorLandscape, portrait, keepCurrent
}

enum OfflineFullscreenMode: Equatable {
    case auto, vertical, horizontal
}

enum OfflineAppOrientationPolicy: Equatable {
    case auto, lockLandscape, followSystem
}

struct AppDisplayContext: Equatable {
    var usesInWindowFullscreen: Bool = false
    var isInMultiWindowMode: Bool = false
    var isPhonePlayerOrientation: Bool = true
}

enum OfflineVideoPlaybackPolicy {
    private static let orientationPortrait = 1
    private static let orientationLandscape = 0

    private static func resolvePhoneFullscreenEnterOrientation(_ fullscreenMode: OfflineFullscreenMode, isVerticalVideo: Bool) -> Int? {
        if fullscreenMode == .vertical || isVerticalVideo { return orientationPortrait }
        if fullscreenMode == .auto { return nil }
        return orientationLandscape
    }

    static func resolveOfflineRequestedOrientationMode(isFullscreen: Bool, usesInWindowFullscreen: Bool, isPhonePlayerOrientation: Bool = true, fullscreenMode: OfflineFullscreenMode = .auto, isVerticalVideo: Bool = false, isInMultiWindowMode: Bool = false, appOrientationPolicy: OfflineAppOrientationPolicy = .auto) -> OfflineRequestedOrientationMode {
        if usesInWindowFullscreen { return .unspecified }
        if appOrientationPolicy == .lockLandscape {
            if isInMultiWindowMode { return .unspecified }
            if isFullscreen && fullscreenMode == .vertical { return .portrait }
            return .sensorLandscape
        }
        if appOrientationPolicy == .followSystem {
            if isInMultiWindowMode || !isFullscreen { return .unspecified }
            let orientation = resolvePhoneFullscreenEnterOrientation(fullscreenMode, isVerticalVideo: isVerticalVideo)
            if orientation == orientationPortrait { return .unspecified }
            if orientation == nil { return .keepCurrent }
            return .sensorLandscape
        }
        if !isPhonePlayerOrientation {
            if isInMultiWindowMode || !isFullscreen { return .unspecified }
            let orientation = resolvePhoneFullscreenEnterOrientation(fullscreenMode, isVerticalVideo: false)
            if orientation == orientationPortrait { return .portrait }
            if orientation == nil { return .keepCurrent }
            return .sensorLandscape
        }
        if !isFullscreen { return .portrait }
        let orientation = resolvePhoneFullscreenEnterOrientation(fullscreenMode, isVerticalVideo: isVerticalVideo)
        if orientation == orientationPortrait { return .portrait }
        if orientation == nil { return .keepCurrent }
        return .sensorLandscape
    }

    static func resolveOfflineRequestedOrientationMode(isFullscreen: Bool, displayContext: AppDisplayContext, fullscreenMode: OfflineFullscreenMode, isVerticalVideo: Bool, isInMultiWindowMode: Bool? = nil, appOrientationPolicy: OfflineAppOrientationPolicy = .auto) -> OfflineRequestedOrientationMode {
        resolveOfflineRequestedOrientationMode(isFullscreen: isFullscreen, usesInWindowFullscreen: displayContext.usesInWindowFullscreen, isPhonePlayerOrientation: displayContext.isPhonePlayerOrientation, fullscreenMode: fullscreenMode, isVerticalVideo: isVerticalVideo, isInMultiWindowMode: isInMultiWindowMode ?? displayContext.isInMultiWindowMode, appOrientationPolicy: appOrientationPolicy)
    }

    static func shouldResumePlaybackAfterOfflineSeek(playbackState: Int, wasPlayingBeforeSeek: Bool, targetPositionMs: Int64, durationMs: Int64) -> Bool {
        if targetPositionMs < 0 { return false }
        let cappedDurationMs = max(durationMs, 0)
        return wasPlayingBeforeSeek || (playbackState == 4 && (cappedDurationMs <= 0 || targetPositionMs < cappedDurationMs))
    }

    static func resolveOfflinePersistedPlaybackPosition(currentPositionMs: Int64, durationMs: Int64) -> Int64 {
        let safeCurrent = max(currentPositionMs, 0)
        let safeDuration = max(durationMs, 0)
        if safeDuration > 0 && safeCurrent >= safeDuration - 1500 { return 0 }
        return safeCurrent
    }

    static func shouldShowOfflineDanmakuControl(localSegmentCount: Int, isAudioOnly: Bool) -> Bool {
        localSegmentCount > 0 && !isAudioOnly
    }

    static func shouldShowOfflineDanmakuLayer(localSegmentCount: Int, isAudioOnly: Bool, danmakuEnabled: Bool, inPip: Bool = false, hideInPip: Bool = false) -> Bool {
        danmakuEnabled && !(inPip && hideInPip) && shouldShowOfflineDanmakuControl(localSegmentCount: localSegmentCount, isAudioOnly: isAudioOnly)
    }
}