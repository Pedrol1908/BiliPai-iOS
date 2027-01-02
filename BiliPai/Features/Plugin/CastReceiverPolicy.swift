import Foundation

/// 上游 plugin/googlecast/CastOptionsProvider.kt 的 Swift 对照：Google Cast 默认媒体接收器 ID、OptionsProvider 类名与无额外会话提供者。
enum CastReceiverPolicy {
    static let defaultReceiverAppId = "CC1AD845"
    static let optionsProviderClassName = "com.android.purebilibili.feature.plugin.googlecast.CastOptionsProvider"

    static func resolveReceiverApplicationId() -> String { defaultReceiverAppId }
    static func resolveAdditionalSessionProviders() -> [String]? { nil }
    static func shouldUseDefaultReceiverAppId() -> Bool { true }
}

func resolveCastOptionsSpec(receiverAppId: String? = nil) -> (receiverAppId: String, additionalSessionProviders: [String]?) {
    (receiverAppId?.isEmpty == false ? receiverAppId! : CastReceiverPolicy.resolveReceiverApplicationId(), CastReceiverPolicy.resolveAdditionalSessionProviders())
}