import Foundation

/// 上游 audio/lyrics/halcyon/PlayerMiniLyrics.kt 的 Swift 对照：封面区迷你歌词预览（当前行/下一行、卡拉 OK 进度按位置插值、单行省略居中、播放且可见才刷新）。
struct PlayerMiniLyricsSpec: Equatable {
    var currentLine: String?
    var nextLine: String?
    var lineProgress: Float
    var karaokeFillProgress: Float
    var isVisible: Bool
    var shouldRefreshPerFrame: Bool
    var textAlignment: String = "CENTER"
    var maxLines: Int = 2
}

func resolvePlayerMiniLyricsSpec(currentLine: String?, nextLine: String?, positionMs: Int64, lineStartMs: Int64?, lineEndMs: Int64?, isPlaying: Bool, isVisible: Bool) -> PlayerMiniLyricsSpec {
    let hasLine = !(currentLine?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
    guard hasLine, let lineStart = lineStartMs, let lineEnd = lineEndMs, lineEnd > lineStart else {
        return PlayerMiniLyricsSpec(currentLine: hasLine ? currentLine : nil, nextLine: nextLine?.isEmpty == false ? nextLine : nil, lineProgress: 0, karaokeFillProgress: 0, isVisible: isVisible && isPlaying, shouldRefreshPerFrame: false)
    }
    let raw = Double(positionMs - lineStart) / Double(lineEnd - lineStart)
    let progress = Float(min(max(raw, 0), 1))
    return PlayerMiniLyricsSpec(currentLine: currentLine, nextLine: nextLine?.isEmpty == false ? nextLine : nil, lineProgress: progress, karaokeFillProgress: progress, isVisible: isVisible && isPlaying, shouldRefreshPerFrame: isPlaying && isVisible)
}

func resolvePlayerMiniLyricsLineIndex(lineStartMsList: [Int64], positionMs: Int64) -> Int {
    var index = 0
    for (i, start) in lineStartMsList.enumerated() where positionMs >= start { index = i }
    return index
}