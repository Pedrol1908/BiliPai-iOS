import Foundation

/// 上游 video/ui/components/LandscapeDanmakuComposer.kt 的 Swift 对照：横屏弹幕发送器（不透明编辑器 0xFF0B0B0B / 0xFFF4F5F7、发送中禁用与 VIP 渐变颜色门槛）。
let LANDSCAPE_DANMAKU_SURFACE_COLOR: UInt32 = 0xFF0B0B0B
let LANDSCAPE_DANMAKU_INPUT_COLOR: UInt32 = 0xFFF4F5F7

struct LandscapeDanmakuComposerSpec: Equatable {
    var visible: Bool
    var isSending: Bool
    var canSend: Bool
    var vipColorAvailable: Bool
    var messageLength: Int
    var attentionCommand: Bool
    var surfaceColorHex: UInt32 = LANDSCAPE_DANMAKU_SURFACE_COLOR
    var inputColorHex: UInt32 = LANDSCAPE_DANMAKU_INPUT_COLOR
}

func resolveLandscapeDanmakuComposerSpec(visible: Bool, isSending: Bool, message: String, initialColor: Int, vipColorAvailable: Bool, attentionCommand: Bool) -> LandscapeDanmakuComposerSpec {
    let trimmed = message.trimmingCharacters(in: .whitespacesAndNewlines)
    return LandscapeDanmakuComposerSpec(visible: visible, isSending: isSending, canSend: visible && !isSending && !trimmed.isEmpty, vipColorAvailable: vipColorAvailable, messageLength: trimmed.count, attentionCommand: attentionCommand && !trimmed.isEmpty)
}

func resolveLandscapeDanmakuEffectColor(initialColor: Int, vipColorAvailable: Bool) -> Int {
    if initialColor == DANMAKU_SEND_VIP_GRADUAL_COLOR && !vipColorAvailable { return 0xFFFFFF }
    return initialColor
}