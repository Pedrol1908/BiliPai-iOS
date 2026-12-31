import Foundation

/// 上游 PlayerToastPolicy.kt 的 Swift 对照：播放器提示展示类型。
enum PlayerToastPresentation: Equatable { case standard, centeredHighlight, playbackResume, likeFeedback }
struct PlayerToastMessage: Equatable { let message: String; let presentation: PlayerToastPresentation; let mediaKey: String? }

enum PlayerToastPolicy {
    static func buildPlayerToastMessage(_ message: String) -> PlayerToastMessage {
        PlayerToastMessage(message: message, presentation: .standard, mediaKey: nil)
    }

    static func buildQualityToastMessage(_ message: String) -> PlayerToastMessage {
        PlayerToastMessage(message: message, presentation: .centeredHighlight, mediaKey: nil)
    }
}