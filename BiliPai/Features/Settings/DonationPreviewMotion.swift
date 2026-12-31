import Foundation
import CoreGraphics

/// 上游 DonationPreviewMotion.kt 的 Swift 对照：赞赏码预览容器尺寸随进度插值。
enum DonationPreviewMotion {
    static func containerSize(compact: CGSize, preview: CGSize, progress: Float) -> CGSize {
        let fraction = CGFloat(min(max(progress, 0), 1))
        return CGSize(width: (compact.width + (preview.width - compact.width) * fraction).rounded(), height: (compact.height + (preview.height - compact.height) * fraction).rounded())
    }
}