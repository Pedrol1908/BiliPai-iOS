import Foundation

/// 上游 video/ui/components/PlainLandscapeDanmakuComposer.kt 的 Swift 对照：横屏弹幕普通发送弹窗（初始颜色/模式/字号/文本/高能命令；发送中禁用；安全区与 IME 适配；非玻璃） 。
struct PlainLandscapeDanmakuComposerSpec: Equatable {
    var visible: Bool
    var isSending: Bool
    var initialColor: Int
    var initialMode: Int
    var initialFontSize: Int
    var initialText: String
    var initialAttentionCommand: Bool
    var usesSafeDrawingInsets: Bool = true
    var usesImePadding: Bool = true
    var isPlainNonGlassDialog: Bool = true
}

func resolvePlainLandscapeDanmakuComposerSpec(visible: Bool, isSending: Bool, initialColor: Int, initialMode: Int, initialFontSize: Int, initialText: String, initialAttentionCommand: Bool) -> PlainLandscapeDanmakuComposerSpec {
    PlainLandscapeDanmakuComposerSpec(visible: visible, isSending: isSending, initialColor: initialColor, initialMode: initialMode, initialFontSize: initialFontSize, initialText: initialText, initialAttentionCommand: initialAttentionCommand)
}

struct PlainLandscapeDanmakuPayload: Equatable {
    var message: String
    var color: Int
    var mode: Int
    var fontSize: Int
    var attentionCommand: Bool
}

func resolvePlainLandscapeDanmakuSendEnabled(message: String, isSending: Bool) -> Bool {
    !isSending && !message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
}

func resolvePlainLandscapeDanmakuPayload(message: String, color: Int, mode: Int, fontSize: Int, attentionCommand: Bool) -> PlainLandscapeDanmakuPayload {
    PlainLandscapeDanmakuPayload(message: message.trimmingCharacters(in: .whitespacesAndNewlines), color: color, mode: mode, fontSize: fontSize, attentionCommand: attentionCommand)
}