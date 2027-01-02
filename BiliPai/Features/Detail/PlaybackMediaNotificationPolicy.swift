import Foundation

/// 上游 video/player/PlaybackMediaNotificationProvider.kt 的 Swift 对照：复用标准媒体通知与动作，只保留应用外观与下一曲/播放/上一曲顺序，通知创建后回调装饰。
let PLAYBACK_MEDIA_NOTIFICATION_CHANNEL_ID = "mini_player_channel"

struct PlaybackMediaNotificationSpec: Equatable {
    var channelId: String = PLAYBACK_MEDIA_NOTIFICATION_CHANNEL_ID
    var transportActionOrder: [String] = ["NEXT", "PLAY_PAUSE", "PREVIOUS"]
    var decoratesAppearance: Bool = true
    var notifiesAfterCreation: Bool = true
    var delegatesStandardActions: Bool = true
}

func resolvePlaybackMediaNotificationSpec() -> PlaybackMediaNotificationSpec { PlaybackMediaNotificationSpec() }

func resolvePlaybackMediaNotificationOrderedActions(_ actions: [String]) -> [String] {
    let order = ["NEXT", "PLAY_PAUSE", "PREVIOUS"]
    var result = order.filter { actions.contains($0) }
    result.append(contentsOf: actions.filter { !order.contains($0) })
    return result
}

func shouldApplyCustomNotificationAppearanceAfterStandardActions() -> Bool { true }