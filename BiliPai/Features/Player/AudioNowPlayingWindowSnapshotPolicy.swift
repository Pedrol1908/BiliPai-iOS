import Foundation

/// 上游 audio/screen/AudioNowPlayingWindowSnapshot.kt 的 Swift 对照：当前播放条快照的像素边界取整、窗口裁剪与 80% 可见度门控。
struct AudioNowPlayingSnapshotBounds: Equatable {
    let left: Double
    let top: Double
    let right: Double
    let bottom: Double

    var isEmpty: Bool { !(right > left) || !(bottom > top) }
    var isFinite: Bool { left.isFinite && top.isFinite && right.isFinite && bottom.isFinite }
}

struct AudioNowPlayingWindowBounds: Equatable {
    let left: Int
    let top: Int
    let width: Int
    let height: Int
}

struct AudioNowPlayingSnapshotSource: Equatable {
    let left: Int
    let top: Int
    let right: Int
    let bottom: Int

    var width: Int { right - left }
    var height: Int { bottom - top }
    var isEmpty: Bool { width <= 0 || height <= 0 }
}

func resolveAudioNowPlayingSnapshotSource(bounds: AudioNowPlayingSnapshotBounds, window: AudioNowPlayingWindowBounds) -> AudioNowPlayingSnapshotSource? {
    if bounds.isEmpty || !bounds.isFinite { return nil }
    let raw = AudioNowPlayingSnapshotSource(
        left: Int(floor(bounds.left)),
        top: Int(floor(bounds.top)),
        right: Int(ceil(bounds.right)),
        bottom: Int(ceil(bounds.bottom))
    )
    if raw.isEmpty { return nil }
    let windowRight = window.left + window.width
    let windowBottom = window.top + window.height
    let source = AudioNowPlayingSnapshotSource(
        left: min(max(raw.left, window.left), windowRight),
        top: min(max(raw.top, window.top), windowBottom),
        right: min(max(raw.right, window.left), windowRight),
        bottom: min(max(raw.bottom, window.top), windowBottom)
    )
    if source.isEmpty { return nil }
    if source.width * 5 < raw.width * 4 || source.height * 5 < raw.height * 4 { return nil }
    return source
}

func resolveAudioNowPlayingSnapshotCornerRadius(cornerRadiusPx: Float?, width: Int, height: Int) -> Float {
    let limit = Float(min(width, height)) / 2
    let requested = cornerRadiusPx ?? limit
    return min(max(requested, 0), max(limit, 0))
}