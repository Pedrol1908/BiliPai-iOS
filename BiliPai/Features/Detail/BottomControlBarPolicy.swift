import Foundation

/// 上游 video/ui/overlay/BottomControlBar.kt 的 Swift 对照：底部控制条（可拖动时长回退、预览/过渡位置钳制、触摸映射进度、字幕轨过滤去重与共享外层进度条手势宿主）。
struct PlayerProgressSpec: Equatable { var current: Int64 = 0; var duration: Int64 = 0; var buffered: Int64 = 0 }

func resolveSeekableDurationMsSpec(playbackDurationMs: Int64, fallbackDurationMs: Int64) -> Int64 {
    playbackDurationMs > 0 ? playbackDurationMs : max(fallbackDurationMs, 0)
}

func resolveDisplayedPlayerProgressSpec(progress: PlayerProgressSpec, previewPositionMs: Int64?, previewActive: Bool, transitionPositionMs: Int64?) -> PlayerProgressSpec {
    let duration = max(progress.duration, 0)
    func clampCurrent(_ value: Int64) -> Int64 { duration > 0 ? min(max(value, 0), duration) : max(value, 0) }
    if previewActive, let preview = previewPositionMs {
        var next = progress; next.current = clampCurrent(preview); return next
    }
    let held = transitionPositionMs ?? progress.current
    var next = progress; next.current = clampCurrent(held); return next
}

func resolveDisplayedPlayerProgressWithOverrideSpec(progress: PlayerProgressSpec, overridePositionMs: Int64?) -> PlayerProgressSpec {
    guard let override = overridePositionMs else { return progress }
    let duration = max(progress.duration, 0)
    var next = progress
    next.current = duration > 0 ? min(max(override, 0), duration) : max(override, 0)
    return next
}

func resolveSeekPreviewTargetPositionMsSpec(displayPositionMs: Int64, dragTargetPositionMs: Int64, isSeekScrubbing: Bool) -> Int64 {
    max(isSeekScrubbing ? dragTargetPositionMs : displayPositionMs, 0)
}

func resolveSeekDragCommitPositionMsSpec(dragStartPositionMs: Int64, latestDragPositionMs: Int64) -> Int64 {
    latestDragPositionMs >= 0 ? latestDragPositionMs : max(dragStartPositionMs, 0)
}

func resolveSeekPositionFromTouchSpec(touchX: Float, containerWidthPx: Float, durationMs: Int64) -> Int64 {
    guard durationMs > 0, containerWidthPx > 0 else { return 0 }
    let fraction = min(max(touchX / containerWidthPx, 0), 1)
    let raw = Int64((Float(durationMs) * fraction).rounded())
    return min(max(raw, 0), durationMs)
}

func shouldCancelSeekDragOnPointerInputCompletionSpec(dragInProgress: Bool) -> Bool { dragInProgress }

func resolveVideoProgressBarSeekGestureHostSpec(hasChapterLabel: Bool) -> String { "SHARED_OUTER_CONTAINER" }

func resolveSubtitlePanelTrackOptionsSpec(tracks: [(trackKey: String, label: String)]) -> [(trackKey: String, label: String)] {
    var seen = Set<String>()
    return tracks.filter { !$0.trackKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !$0.label.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && seen.insert($0.trackKey).inserted }
}