import Foundation

/// 上游 live/LiveRoomPreferences.kt 的 Swift 对照：SuperChat 样式预览合并与弹幕拖动/待确认提交状态机。
struct LiveFlashStyle: Equatable {
    let width: Int
    let opacity: Float
    let scale: Float
}

func resolveLiveFlashStyle(savedWidth: Int, savedOpacity: Float, savedScale: Float, preview: [LiveDanmakuStyleOption: Float]) -> LiveFlashStyle {
    LiveFlashStyle(
        width: preview[.superChatWidth].map { Int($0.rounded()) } ?? savedWidth,
        opacity: preview[.superChatOpacity] ?? savedOpacity,
        scale: preview[.superChatScale] ?? savedScale
    )
}

struct LiveDanmakuStylePreviewState: Equatable {
    private(set) var pending: [LiveDanmakuStyleOption: Float] = [:]
    private(set) var dragging: [LiveDanmakuStyleOption: Float] = [:]

    /// 拖动中的值覆盖待确认提交值。
    var preview: [LiveDanmakuStyleOption: Float] {
        pending.merging(dragging) { _, new in new }
    }

    mutating func previewStyle(option: LiveDanmakuStyleOption, value: Float) {
        dragging[option] = value
    }

    mutating func discardPreview() {
        dragging.removeAll()
    }

    /// 提交后移除拖动项；与已保存值相差小于 0.0001 时直接清掉待确认项。
    mutating func commitStyle(option: LiveDanmakuStyleOption, value: Float, savedValue: Float) {
        if abs(savedValue - value) < 0.0001 { pending.removeValue(forKey: option) } else { pending[option] = value }
        dragging.removeValue(forKey: option)
    }

    /// 仅清理已由存储确认的提交，较早的回流不能覆盖新的拖动。
    mutating func observeSavedValues(savedValue: (LiveDanmakuStyleOption) -> Float) {
        for (option, value) in pending where abs(savedValue(option) - value) < 0.0001 {
            pending.removeValue(forKey: option)
        }
    }
}