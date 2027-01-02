import Foundation

/// 上游 live/LiveRealtimeMessagePolicy.kt 的 Swift 对照：直播实时消息分发（cmd → 动作类型、WATCHED/在线人数/标题更新、开播准备与封禁阻断、大航海事件去重键）。
enum LiveRealtimeActionKindSpec: String, Equatable {
    case ignore = "IGNORE"
    case refreshPlayback = "REFRESH_PLAYBACK"
    case roomUnavailable = "ROOM_UNAVAILABLE"
    case roomBlocked = "ROOM_BLOCKED"
    case updateWatchedText = "UPDATE_WATCHED_TEXT"
    case updateOnlineRankCount = "UPDATE_ONLINE_RANK_COUNT"
    case updateRoomTitle = "UPDATE_ROOM_TITLE"
    case emitChat = "EMIT_CHAT"
    case emitSuperChat = "EMIT_SUPER_CHAT"
    case removeSuperChats = "REMOVE_SUPER_CHATS"
    case recallDanmaku = "RECALL_DANMAKU"
    case refreshRedPocket = "REFRESH_RED_POCKET"
    case updateVote = "UPDATE_VOTE"
}

struct LiveRealtimeResolvedActionSpec: Equatable {
    var kind: LiveRealtimeActionKindSpec
    var payloadText: String?
    var count: Int64?
}

func resolveLiveRealtimeActionKindSpec(cmd: String, hasPayloadText: Bool = true, onlineCount: Int64? = nil) -> LiveRealtimeResolvedActionSpec {
    if cmd.hasPrefix("DANMU_MSG") { return LiveRealtimeResolvedActionSpec(kind: .emitChat, payloadText: nil, count: nil) }
    if cmd == "SUPER_CHAT_MESSAGE" || cmd == "SUPER_CHAT_MESSAGE_JPN" { return LiveRealtimeResolvedActionSpec(kind: .emitSuperChat, payloadText: nil, count: nil) }
    if cmd == "SUPER_CHAT_MESSAGE_DELETE" { return LiveRealtimeResolvedActionSpec(kind: .removeSuperChats, payloadText: nil, count: nil) }
    if cmd == "WATCHED_CHANGE" { return hasPayloadText ? LiveRealtimeResolvedActionSpec(kind: .updateWatchedText, payloadText: nil, count: nil) : LiveRealtimeResolvedActionSpec(kind: .ignore, payloadText: nil, count: nil) }
    if cmd == "ONLINE_RANK_COUNT" {
        guard let count = onlineCount, count >= 0 else { return LiveRealtimeResolvedActionSpec(kind: .ignore, payloadText: nil, count: nil) }
        return LiveRealtimeResolvedActionSpec(kind: .updateOnlineRankCount, payloadText: nil, count: count)
    }
    if cmd == "ROOM_CHANGE" || cmd == "ROOM_REAL_TIME_MESSAGE_UPDATE" { return hasPayloadText ? LiveRealtimeResolvedActionSpec(kind: .updateRoomTitle, payloadText: nil, count: nil) : LiveRealtimeResolvedActionSpec(kind: .ignore, payloadText: nil, count: nil) }
    if cmd == "PLAYURL_RELOAD" || cmd == "LIVE" { return LiveRealtimeResolvedActionSpec(kind: .refreshPlayback, payloadText: nil, count: nil) }
    if cmd == "PREPARING" { return LiveRealtimeResolvedActionSpec(kind: .roomUnavailable, payloadText: "主播暂未开播", count: nil) }
    if cmd == "CUT_OFF" || cmd == "CUT_OFF_V2" || cmd == "WARNING" { return LiveRealtimeResolvedActionSpec(kind: .roomBlocked, payloadText: nil, count: nil) }
    if cmd == "RECALL_DANMU_MSG" { return hasPayloadText ? LiveRealtimeResolvedActionSpec(kind: .recallDanmaku, payloadText: nil, count: nil) : LiveRealtimeResolvedActionSpec(kind: .ignore, payloadText: nil, count: nil) }
    if cmd.hasPrefix("POPULARITY_RED_POCKET") { return LiveRealtimeResolvedActionSpec(kind: .refreshRedPocket, payloadText: "直播间红包状态更新", count: nil) }
    return LiveRealtimeResolvedActionSpec(kind: .ignore, payloadText: nil, count: nil)
}

func liveGuardEventKey(uid: Int64, mid: Int64, guardLevel: Int, level: Int, num: Int, startTime: Int64, endTime: Int64) -> String {
    let resolvedUid = uid > 0 ? uid : mid
    let resolvedLevel = guardLevel > 0 ? guardLevel : level
    let resolvedNum = max(num, 1)
    if resolvedUid <= 0 || (startTime <= 0 && endTime <= 0) { return "" }
    return "guard:\(resolvedUid):\(resolvedLevel):\(resolvedNum):\(startTime):\(endTime)"
}