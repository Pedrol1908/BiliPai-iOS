import Foundation

/// 上游 MusicArtworkRotationPolicy.kt 的 Swift 对照：封面旋转条件与按倍速调整周期。
enum MusicArtworkRotationPolicy {
    static let artworkRotationDurationMs: Int64 = 24_000
    static func shouldRotateMusicArtwork(isPlaying: Bool, reduceMotion: Bool) -> Bool { isPlaying && !reduceMotion }
    static func resolveMusicArtworkRotationDurationMs(playbackSpeed: Float) -> Int {
        let speed = min(max(playbackSpeed, 0.25), 4)
        return max(Int(Float(artworkRotationDurationMs) / speed), 250)
    }
}