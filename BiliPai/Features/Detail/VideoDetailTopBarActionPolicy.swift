import Foundation

/// 上游 VideoDetailTopBarActionPolicy.kt 的 Swift 对照：详情顶栏返回/主页动作选择。
enum VideoDetailTopBarAction: Equatable {
    case back, home
}

enum VideoDetailTopBarActionPolicy {
    static func resolveAction(isHomeButton: Bool) -> VideoDetailTopBarAction {
        isHomeButton ? .home : .back
    }
}