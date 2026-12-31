import Foundation

/// 上游 DanmakuTapAnchor.kt 的 Swift 对照：将弹幕局部命中边界换算为窗口坐标并裁剪到可见视口。
struct DanmakuTapAnchor {
    let left: Float
    let top: Float
    let right: Float
    let bottom: Float
    let tapX: Float
    let likeCount: Int
    let owner: AnyObject?
    let viewportLeft: Float
    let viewportTop: Float
    let viewportRight: Float
    let viewportBottom: Float
}

enum DanmakuTapAnchorFactory {
    static func createClampedDanmakuTapAnchor(itemLeftLocal: Float, itemTopLocal: Float, itemRightLocal: Float, itemBottomLocal: Float, tapXLocal: Float, viewportOriginX: Float, viewportOriginY: Float, viewportWidth: Float, viewportHeight: Float, likeCount: Int = 0, owner: AnyObject? = nil) -> DanmakuTapAnchor {
        let viewportLeft = viewportOriginX
        let viewportTop = viewportOriginY
        let viewportRight = viewportOriginX + max(viewportWidth, 0)
        let viewportBottom = viewportOriginY + max(viewportHeight, 0)
        let rawLeft = viewportOriginX + itemLeftLocal
        let rawRight = viewportOriginX + itemRightLocal
        let rawTop = viewportOriginY + itemTopLocal
        let rawBottom = viewportOriginY + itemBottomLocal
        let left = min(max(rawLeft, viewportLeft), viewportRight)
        let right = max(min(rawRight, viewportRight), left)
        let top = min(max(rawTop, viewportTop), viewportBottom)
        let bottom = max(min(rawBottom, viewportBottom), top)
        let tapX = min(max(viewportOriginX + tapXLocal, left), right)
        return DanmakuTapAnchor(left: left, top: top, right: right, bottom: bottom, tapX: tapX, likeCount: likeCount, owner: owner, viewportLeft: viewportLeft, viewportTop: viewportTop, viewportRight: viewportRight, viewportBottom: viewportBottom)
    }
}