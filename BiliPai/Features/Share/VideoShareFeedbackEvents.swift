import Foundation

/// 上游 VideoShareFeedbackEvents.kt 的 Swift 对照：仅在准备完成/复制链接/应用内发送确认后发出反馈事件。
final class VideoShareFeedbackEvents {
    static let shared = VideoShareFeedbackEvents()
    static let notificationName = Notification.Name("bilipai.videoShare.feedback")
    private init() {}

    static func prepared(bvid: String) {
        NotificationCenter.default.post(name: notificationName, object: bvid)
    }
}