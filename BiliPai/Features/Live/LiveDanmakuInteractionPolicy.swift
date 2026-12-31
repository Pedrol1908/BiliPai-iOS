import Foundation

/// 上游 LiveDanmakuInteractionPolicy.kt 的 Swift 对照：弹幕举报/互动归属房间解析。
enum LiveDanmakuInteractionPolicy {
    static func resolveReportRoomId(currentRoomId: Int64, originRoomId: Int64) -> Int64? {
        guard currentRoomId > 0 else { return nil }
        let roomId = originRoomId > 0 ? originRoomId : currentRoomId
        return roomId == currentRoomId ? roomId : nil
    }
}
