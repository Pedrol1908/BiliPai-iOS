import Foundation

/// 上游 live/components/LiveSuperChatFlashOverlay.kt 的 Swift 对照：醒目留言全屏提示浮层（自动消失时长、点击关闭、上下滑入淡出、最大宽度与多条排队）。
struct LiveSuperChatFlashSpec: Equatable {
    var visible: Bool
    var messageId: String
    var displayMillis: Int64
    var dismissOnTap: Bool = true
    var slidesVertically: Bool = true
    var maxWidthDp: Float = 320
    var pendingCount: Int
}

func resolveLiveSuperChatFlashSpec(visible: Bool, messageId: String, displayMillis: Int64 = 5000, pendingCount: Int) -> LiveSuperChatFlashSpec {
    LiveSuperChatFlashSpec(visible: visible, messageId: messageId, displayMillis: max(displayMillis, 0), pendingCount: max(pendingCount, 0))
}

func shouldAdvanceLiveSuperChatQueue(elapsedMillis: Int64, displayMillis: Int64) -> Bool {
    let display = max(displayMillis, 0)
    return display == 0 || elapsedMillis >= display
}

func resolveNextLiveSuperChatFlashId(queue: [String], current: String?) -> String? {
    queue.first { $0 != current } ?? queue.first
}