import Foundation

/// 上游 message/MessageActionDialog.kt 的 Swift 对照：消息操作弹窗（点击操作先关闭再执行；鼠标右键/触屏长按/手写笔次键唤出）。
struct MessageActionSpec: Equatable {
    var id: String
    var title: String
}

func resolveMessageActionInvocationOrder() -> [String] { ["dismiss", "run"] }

func shouldOpenMessageActionDialogOnSecondaryOrStylusPress(isSecondaryOrStylus: Bool) -> Bool { isSecondaryOrStylus }

func shouldCloseMessageActionDialogOnSelect() -> Bool { true }