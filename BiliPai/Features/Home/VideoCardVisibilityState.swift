import Foundation

/// 上游 VideoCardVisibilityState.kt 的 Swift 对照：卡片窗口可见性与图片加载权限合并（观察器由 SwiftUI onAppear/GeometryReader 绑定）。
final class VideoCardVisibilityState {
    var visible: Bool = false
    private let pageAllowed: (() -> Bool)?

    init(pageAllowed: (() -> Bool)? = nil) {
        self.pageAllowed = pageAllowed
    }

    var imageWorkAllowed: Bool {
        (pageAllowed?() ?? true) && visible
    }

    func updateVisibility(_ isVisible: Bool) {
        visible = isVisible
    }
}