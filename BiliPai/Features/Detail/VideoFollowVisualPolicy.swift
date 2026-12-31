import Foundation

/// 上游 VideoFollowVisualPolicy.kt 的 Swift 对照：视频关注按钮/文字/角标色调策略。
enum FollowButtonTone: Equatable { case primary, primaryContainer }
enum FollowTextTone: Equatable { case onPrimary, onPrimaryContainer }
enum FollowBadgeTone: Equatable { case primary }
struct VideoFollowVisualPolicy: Equatable { let detailButtonTone: FollowButtonTone; let detailTextTone: FollowTextTone; let relatedBadgeTone: FollowBadgeTone? }

enum VideoFollowVisualPolicyResolver {
    static func resolveVideoFollowVisualPolicy(isFollowing: Bool, darkTheme: Bool) -> VideoFollowVisualPolicy {
        if isFollowing {
            return VideoFollowVisualPolicy(detailButtonTone: .primaryContainer, detailTextTone: .onPrimaryContainer, relatedBadgeTone: .primary)
        }
        if darkTheme {
            return VideoFollowVisualPolicy(detailButtonTone: .primary, detailTextTone: .onPrimary, relatedBadgeTone: nil)
        }
        return VideoFollowVisualPolicy(detailButtonTone: .primaryContainer, detailTextTone: .onPrimaryContainer, relatedBadgeTone: .primary)
    }
}