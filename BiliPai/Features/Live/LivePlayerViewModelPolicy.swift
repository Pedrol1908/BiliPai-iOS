import Foundation

/// 上游 live/LivePlayerViewModel.kt 的 Swift 对照：直播间播放器状态模型（动态在线统计默认值、成功态默认开关与 4 种事件、本地屏蔽位对云端 rank/verify 的覆盖规则）。
struct LiveRoomDynamicStatsSpec: Equatable {
    var watchedText: String = ""
    var onlineRankText: String = ""
    var onlineRankCountText: String = ""
}

struct LiveShieldLocalFlagsSpec: Equatable {
    let rank: Bool?
    let verify: Bool?
}

struct LivePlayerSuccessStateSpec: Equatable {
    var playUrl: String
    var allPlayUrls: [String] = []
    var currentUrlIndex: Int = 0
    var currentQuality: Int
    var isFollowing: Bool = false
    var isDanmakuEnabled: Bool = true
    var isAudioOnly: Bool = false
    var playbackRevision: Int64 = 0
}

enum LivePlayerEventKindSpec: String, Equatable {
    case toast
    case likeFeedback
    case danmakuSent
    case emoticonSent
}

func resolveLiveShieldRankSpec(_ flags: LiveShieldLocalFlagsSpec?, cloudRank: Int) -> Int {
    guard let flags = flags else { return cloudRank }
    if flags.rank == false { return 0 }
    return max(cloudRank, 1)
}

func resolveLiveShieldVerifySpec(_ flags: LiveShieldLocalFlagsSpec?, cloudVerify: Int) -> Int {
    guard let flags = flags else { return cloudVerify }
    if flags.verify == false { return 0 }
    return max(cloudVerify, 1)
}