import Foundation

/// 上游 HomeAvatarActionPolicy.kt 的 Swift 对照：首页头像点击动作。
enum HomeAvatarAction: Equatable {
    case openDrawer, openProfile, openLogin
}

enum HomeAvatarActionPolicy {
    static func resolveHomeAvatarAction(isLoggedIn: Bool, isHomeDrawerEnabled: Bool) -> HomeAvatarAction {
        if !isHomeDrawerEnabled { return .openProfile }
        if isLoggedIn { return .openDrawer }
        return .openLogin
    }
}