import Foundation

/// 直播弹幕发送结果（解析 /msg/send 返回的 data.mode_info）
struct LiveDanmakuSendResult {
    let audited: Bool
    let content: String?
}

/// 直播间醒目留言（SuperChat，适配上游 LiveSuperChatSection / LiveSuperChatStrip）
struct LiveSuperChatMessage: Identifiable, Equatable {
    let id: String
    let uname: String
    let message: String
    let price: Int
    let duration: Int
    let face: String?
}
