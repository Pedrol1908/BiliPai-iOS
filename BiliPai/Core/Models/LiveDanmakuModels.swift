import Foundation

/// 直播弹幕发送结果（解析 /msg/send 返回的 data.mode_info）
struct LiveDanmakuSendResult {
    let audited: Bool
    let content: String?
}
