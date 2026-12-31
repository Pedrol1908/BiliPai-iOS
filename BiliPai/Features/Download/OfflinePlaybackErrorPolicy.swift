import Foundation

/// 上游 OfflinePlaybackErrorPolicy.kt 的 Swift 对照：离线播放错误分类、提示文案与是否可重试。
enum OfflinePlaybackErrorCode: Equatable { case fileMissing, noPermission, corrupt, decodeFailed, generic }
struct OfflinePlaybackFailure: Equatable { let message: String; let canRetry: Bool }

enum OfflinePlaybackErrorPolicy {
    static func resolveOfflinePlaybackFailure(_ errorCode: OfflinePlaybackErrorCode) -> OfflinePlaybackFailure {
        switch errorCode {
        case .fileMissing: return OfflinePlaybackFailure(message: "本地视频文件已丢失，请返回下载列表重新下载。", canRetry: false)
        case .noPermission: return OfflinePlaybackFailure(message: "无法读取本地视频文件，请检查文件访问权限，或返回下载列表重新下载。", canRetry: false)
        case .corrupt: return OfflinePlaybackFailure(message: "视频文件损坏或格式不受支持，请返回下载列表重新下载。", canRetry: false)
        case .decodeFailed: return OfflinePlaybackFailure(message: "视频解码失败，可以重新播放；若仍失败，请返回下载列表重新下载。", canRetry: true)
        case .generic: return OfflinePlaybackFailure(message: "本地视频播放失败，可以重新播放；若仍失败，请检查文件或重新下载。", canRetry: true)
        }
    }
}