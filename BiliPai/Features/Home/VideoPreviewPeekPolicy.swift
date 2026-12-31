import Foundation

/// 上游 VideoPreviewPeekPolicy.kt 的 Swift 对照：长按预览菜单命中/松手结果/吸起变换与会话指针状态。
enum VideoPreviewReleaseOutcome: Equatable {
    case triggerHovered, keepOpen
}

struct VideoPreviewMenuHitTarget {
    let id: String
    let boundsInRoot: CGRect
    let onTrigger: () -> Void
}

struct VideoPreviewLiftTransform: Equatable {
    let translationX: Float
    let translationY: Float
    let scaleX: Float
    let scaleY: Float
}

enum VideoPreviewPeekPolicy {
    static func resolveVideoPreviewHoveredItemId(pointerRootOffset: CGPoint?, targets: [VideoPreviewMenuHitTarget]) -> String? {
        guard let point = pointerRootOffset else { return nil }
        return targets.first(where: { $0.boundsInRoot.contains(point) })?.id
    }

    static func resolveVideoPreviewReleaseOutcome(hoveredItemId: String?, isSlideSelectGesture: Bool = true) -> VideoPreviewReleaseOutcome {
        .keepOpen
    }

    static func resolveVideoPreviewLiftTransform(progress: Float, sourceBoundsInRoot: CGRect?, targetBoundsInRoot: CGRect?) -> VideoPreviewLiftTransform {
        let p = min(max(progress, 0), 1.15)
        guard let source = sourceBoundsInRoot, let target = targetBoundsInRoot, target.width > 1, target.height > 1 else {
            let fallbackScale = 0.90 + (1 - 0.90) * p
            return VideoPreviewLiftTransform(translationX: 0, translationY: (1 - p) * 24, scaleX: fallbackScale, scaleY: fallbackScale)
        }
        let initialScaleX = min(max(Float(source.width / target.width), 0.38), 1.25)
        let initialScaleY = min(max(Float(source.height / target.height), 0.38), 1.25)
        let dx = Float(source.midX - target.midX)
        let dy = Float(source.midY - target.midY)
        let remaining = 1 - p
        return VideoPreviewLiftTransform(translationX: dx * remaining, translationY: dy * remaining, scaleX: initialScaleX + (1 - initialScaleX) * p, scaleY: initialScaleY + (1 - initialScaleY) * p)
    }
}

final class VideoPreviewPeekSession {
    private(set) var sourceBoundsInRoot: CGRect? = nil
    private(set) var activePointerRootOffset: CGPoint? = nil
    private(set) var pointerStreamActive: Bool = false
    private(set) var startedFromLongPressHold: Bool = false
    private(set) var hasDraggedBeyondSlop: Bool = false
    private(set) var releaseRequestSeq: Int = 0
    private(set) var lastReleaseWasSlideSelect: Bool = false
    private var streamOriginOffset: CGPoint? = nil

    var isSlideSelectActive: Bool { false }

    func captureSource(bounds: CGRect?) {
        sourceBoundsInRoot = bounds
        activePointerRootOffset = nil
        pointerStreamActive = false
        startedFromLongPressHold = true
        hasDraggedBeyondSlop = false
        streamOriginOffset = nil
    }

    func onPointerMove(rootOffset: CGPoint, touchSlopPx: Float) {
        if !pointerStreamActive {
            pointerStreamActive = true
            streamOriginOffset = rootOffset
            hasDraggedBeyondSlop = false
        } else if !hasDraggedBeyondSlop, let origin = streamOriginOffset {
            let dist = hypot(Double(rootOffset.x - origin.x), Double(rootOffset.y - origin.y))
            if dist >= Double(touchSlopPx) { hasDraggedBeyondSlop = true }
        }
        activePointerRootOffset = isSlideSelectActive ? rootOffset : nil
    }

    func onPointerReleased() {
        let wasSlideSelect = isSlideSelectActive
        pointerStreamActive = false
        startedFromLongPressHold = false
        hasDraggedBeyondSlop = false
        streamOriginOffset = nil
        if wasSlideSelect {
            lastReleaseWasSlideSelect = true
            releaseRequestSeq += 1
        } else {
            activePointerRootOffset = nil
        }
    }

    func clearPointer() {
        pointerStreamActive = false
        startedFromLongPressHold = false
        hasDraggedBeyondSlop = false
        lastReleaseWasSlideSelect = false
        streamOriginOffset = nil
        activePointerRootOffset = nil
    }

    func reset() {
        sourceBoundsInRoot = nil
        clearPointer()
    }
}