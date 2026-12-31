import Foundation

/// 上游 VideoDomainBinding.kt 的 Swift 对照：视频主体代次变化时重新绑定领域状态。
enum VideoDomainBinding {
    static func shouldRebindVideoDomain(current: VideoSubjectSnapshot?, next: VideoSubjectSnapshot) -> Bool {
        current?.generation != next.generation
    }
}