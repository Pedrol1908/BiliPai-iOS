import Foundation

/// 上游 message/notification/MessageNotificationNotifier.kt 的 Swift 对照：消息通知（仅注册消息/服务两条渠道；通知带跳转路由；去重通知 ID；无权限不发送）。
let MESSAGE_NOTIFICATION_CHANNEL_ID = "message_notification"
let MESSAGE_NOTIFICATION_SERVICE_CHANNEL_ID = "message_notification_service"

struct MessageNotificationPayloadSpec: Equatable {
    var notificationId: Int
    var channelId: String
    var title: String
    var body: String
    var navigationRoute: String?
    var canPostNotifications: Bool
}

func resolveMessageNotificationChannels() -> [String] {
    [MESSAGE_NOTIFICATION_CHANNEL_ID, MESSAGE_NOTIFICATION_SERVICE_CHANNEL_ID]
}

func shouldPostMessageNotification(canPostNotifications: Bool, deduped: Bool) -> Bool {
    canPostNotifications && !deduped
}

func resolveMessageNotificationPayload(notificationId: Int, channelId: String, title: String, body: String, conversationMid: Int64, canPostNotifications: Bool) -> MessageNotificationPayloadSpec {
    let route = conversationMid > 0 ? "bilibili://message/session/\(conversationMid)" : nil
    return MessageNotificationPayloadSpec(notificationId: notificationId, channelId: channelId, title: title, body: body, navigationRoute: route, canPostNotifications: canPostNotifications)
}