import Foundation

/// 上游 video/OplusVideoCardTransition.kt 的 Swift 对照：OPPO 旧无缝窗口协议适配（系统管理器存在性判定、view_seamless_open 入口、卡片像素与屏幕几何提供、反射失败回退）。
let OPLUS_SEAMLESS_OPEN_METHOD = "view_seamless_open"
let OPLUS_SEAMLESS_REMOTE_MANAGER_CLASS = "android.app.viewseamless.OplusViewSeamlessRemoteManager"

struct OplusVideoCardTransitionSpec: Equatable {
    var hasSystemManager: Bool
    var protocolAvailable: Bool
    var canSkipBack: Bool
    var canCancel: Bool
    var providesCardPixelsAndGeometry: Bool = true
    var fallsBackToDefaultTransition: Bool
}

func resolveOplusVideoCardTransitionSpec(remoteManagerClassFound: Bool, reflectionSucceeded: Bool) -> OplusVideoCardTransitionSpec {
    let usable = remoteManagerClassFound && reflectionSucceeded
    return OplusVideoCardTransitionSpec(hasSystemManager: remoteManagerClassFound, protocolAvailable: usable, canSkipBack: usable, canCancel: usable, fallsBackToDefaultTransition: !usable)
}

func shouldUseOplusTransition(remoteManagerClassFound: Bool, reflectionSucceeded: Bool) -> Bool { remoteManagerClassFound && reflectionSucceeded }
func oplustTransitionUsesSystemManagedReturn() -> Bool { true }