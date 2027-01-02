import Foundation

/// 上游 video/ui/components/SubReplySheet.kt 的 Swift 对照：楼中楼面板（安全区绘制内边距、最大高度、返回手势处理、材质样式与评论窗口导航）。
struct SubReplySheetSpec: Equatable {
    var visible: Bool
    var maxHeightFraction: Float = 0.85
    var appliesSafeDrawingInsets: Bool = true
    var interceptsBackWhenVisible: Bool
    var usesMiuixStyle: Bool
    var clipsToBounds: Bool = true
}

func resolveSubReplySheetSpec(visible: Bool, isMiuixStyle: Bool, screenHeightDp: Float) -> SubReplySheetSpec {
    SubReplySheetSpec(visible: visible, maxHeightFraction: min(max(0.85, 0.3), 1), interceptsBackWhenVisible: visible, usesMiuixStyle: isMiuixStyle)
}

func shouldDismissSubReplySheetOnBack() -> Bool { true }
func shouldEnableSubReplySheetDragToClose(visible: Bool) -> Bool { visible }