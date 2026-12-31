import Foundation
import CoreGraphics

/// 上游 HomeTopTabGesturePolicy.kt 的 Swift 对照：首页顶部分类拖拽折叠/展开手势与自动折叠状态。
enum HomeTopTabGestureAction: Equatable { case none, collapse, expand }

enum HomeTopTabGesturePolicy {
    static func resolveAction(dragDeltaPx: Float, isCollapsed: Bool, thresholdPx: Float) -> HomeTopTabGestureAction {
        if thresholdPx <= 0 { return .none }
        if !isCollapsed && dragDeltaPx >= thresholdPx { return .collapse }
        if isCollapsed && dragDeltaPx <= -thresholdPx { return .expand }
        return .none
    }

    static func resolveCollapsedHandleHeight() -> CGFloat { 12 }

    static func resolveAutoCollapsed(currentHeaderOffsetPx: Float, isTopTabAutoCollapseEnabled: Bool, collapseThresholdPx: Float = 0.5) -> Bool {
        if !isTopTabAutoCollapseEnabled { return false }
        return currentHeaderOffsetPx <= -collapseThresholdPx
    }

    static func reduceAutoCollapseState(isCollapsed: Bool, scrollDeltaY: Float, isTopTabAutoCollapseEnabled: Bool, minimumScrollDeltaPx: Float = 0.5) -> Bool {
        if !isTopTabAutoCollapseEnabled { return false }
        if scrollDeltaY <= -minimumScrollDeltaPx { return true }
        if scrollDeltaY >= minimumScrollDeltaPx { return false }
        return isCollapsed
    }

    static func resolvePresentationHeight(expandedHeight: CGFloat, isCollapsed: Bool, collapsedHandleHeight: CGFloat = resolveCollapsedHandleHeight()) -> CGFloat {
        isCollapsed ? collapsedHandleHeight : expandedHeight
    }
}