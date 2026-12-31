import Foundation
import CoreGraphics

/// 上游 ArticleDetailLayoutPolicy.kt 的 Swift 对照：专栏详情底部留白与图片宽高比。
enum ArticleDetailLayoutPolicy {
    static func resolveBottomPadding(navigationBarsBottom: CGFloat, extraBottomPadding: CGFloat = 24) -> CGFloat {
        navigationBarsBottom + extraBottomPadding
    }

    static func resolveImageAspectRatio(width: Int, height: Int) -> CGFloat? {
        guard width > 0, height > 0 else { return nil }
        return CGFloat(width) / CGFloat(height)
    }
}