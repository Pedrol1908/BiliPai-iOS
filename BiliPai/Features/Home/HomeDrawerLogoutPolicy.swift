import Foundation

/// 上游 HomeDrawerLogoutPolicy.kt 的 Swift 对照：有退出回调时退出，否则进入个人页。
enum HomeDrawerLogoutPolicy {
    static func resolveLogoutAction(onLogout: (() -> Void)?, onProfileClick: @escaping () -> Void) -> () -> Void {
        onLogout ?? onProfileClick
    }
}