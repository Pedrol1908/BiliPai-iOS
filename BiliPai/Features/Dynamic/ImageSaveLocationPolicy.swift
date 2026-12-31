import Foundation

/// 上游 ImageSaveLocationPolicy.kt 的 Swift 对照：图片保存目标判定（Android SAF 树 URI / MediaStore，iOS 侧对应相册或自定义目录）。
enum ImageSaveDestination: Equatable {
    case mediaStore
    case safTree
}

enum ImageSaveLocationPolicy {
    static func shouldUseImageSaveTreeUri(_ uri: String?) -> Bool {
        guard let uri else { return false }
        let trimmed = uri.trimmingCharacters(in: .whitespacesAndNewlines)
        return !trimmed.isEmpty && trimmed.hasPrefix("content://")
    }

    static func resolveImageSaveDestination(_ uri: String?) -> ImageSaveDestination {
        shouldUseImageSaveTreeUri(uri) ? .safTree : .mediaStore
    }

    static func resolveDefaultImageMediaStoreRelativePath() -> String {
        "Pictures/BiliPai"
    }
}