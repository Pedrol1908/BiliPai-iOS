import Foundation

/// 上游 NagramChatAvatarPlacement.kt 的 Swift 对照：评论头像垂直位置约束。
enum NagramChatAvatarPlacement {
    static let avatarSizeDp = 42
    static func resolveTop(groupTopPx: Int, cellBottomPx: Int, viewportBottomPx: Int, minimumSlotPx: Int, imageBottomOffsetPx: Int) -> Int {
        var y = cellBottomPx
        if y > viewportBottomPx { y = viewportBottomPx }
        if y - minimumSlotPx < groupTopPx { y = groupTopPx + minimumSlotPx }
        if y > cellBottomPx { y = cellBottomPx }
        return y - imageBottomOffsetPx
    }
}