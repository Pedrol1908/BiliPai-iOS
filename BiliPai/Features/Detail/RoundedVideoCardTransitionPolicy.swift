import Foundation

/// 上游 video/RoundedVideoCardTransition.kt 的 Swift 对照：圆角窗口协议适配（仅使用已确认接口签名，不绕过系统准入或隐藏 API 限制，缺失协议时回退）。
let ROUNDED_VIDEO_TRANSITION_SCALED_THUMBNAIL = 103

struct RoundedVideoCardTransitionProtocolSpec: Equatable {
    var openMethodName: String = "makeScaleUpDown"
    var updateMethodName: String = "updateScaleUpDownData"
    var thumbnailTypeCode: Int = ROUNDED_VIDEO_TRANSITION_SCALED_THUMBNAIL
    var available: Bool
    var bypassesHiddenApiRestrictions: Bool = false
}

func resolveRoundedVideoCardTransitionProtocol(reflectionSucceeded: Bool) -> RoundedVideoCardTransitionProtocolSpec {
    RoundedVideoCardTransitionProtocolSpec(available: reflectionSucceeded)
}

func shouldFallbackRoundedVideoCardTransitionWhenProtocolUnavailable(_ available: Bool) -> Bool { !available }
func shouldBypassRoundedTransitionSystemRestrictions() -> Bool { false }