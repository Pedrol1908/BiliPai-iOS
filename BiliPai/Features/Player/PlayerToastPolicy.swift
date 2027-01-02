import Foundation

/// 上游 PlayerToastPolicy.kt 的 Swift 对照：播放器提示展示类型。
enum PlayerToastPolicyPresentation: Equatable { case standard, centeredHighlight, playbackResume, likeFeedback }
struct PlayerToastPolicyMessage: Equatable { let message: String; let presentation: PlayerToastPolicyPresentation; let mediaKey: String? }

enum PlayerToastPolicy {
    static func buildPlayerToastMessage(_ message: String) -> PlayerToastPolicyMessage {
        PlayerToastPolicyMessage(message: message, presentation: .standard, mediaKey: nil)
    }

    static func buildQualityToastMessage(_ message: String) -> PlayerToastPolicyMessage {
        PlayerToastPolicyMessage(message: message, presentation: .centeredHighlight, mediaKey: nil)
    }
}