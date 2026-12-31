import Foundation

/// 上游 ArticleImagePreviewPolicy.kt 的 Swift 对照：专栏正文图片收集与点击预览初始索引。
struct ArticleImagePreviewPayload: Equatable {
    let images: [String]
    let initialIndex: Int
}

enum ArticleImagePreviewPolicy {
    static func collectArticleBodyImageURLs(blocks: [String?]) -> [String] {
        blocks.compactMap { $0 }
    }

    static func resolveArticleImagePreviewPayload(blocks: [String?], tappedBlockIndex: Int) -> ArticleImagePreviewPayload? {
        var tappedImageIndex: Int?
        var images: [String] = []
        for (index, url) in blocks.enumerated() {
            guard let url else { continue }
            images.append(url)
            if index == tappedBlockIndex { tappedImageIndex = images.count - 1 }
        }
        guard let initialIndex = tappedImageIndex else { return nil }
        return ArticleImagePreviewPayload(images: images, initialIndex: initialIndex)
    }
}