import Foundation

/// 上游 share/ShareImageRenderer.kt 的 Swift 对照：分享图片分页导出（按单页高度分页不截断正文、预览保存分享共用同一批文件、页脚/深色主题开关与临时目录）。
let SHARE_IMAGE_CACHE_DIR = "shared_images"
let SHARE_IMAGE_PAGE_WIDTH = 1080

struct ShareImageRendererSpec: Equatable {
    var pageCount: Int
    var pageWidth: Int
    var pageMaxHeight: Int
    var includesFooter: Bool
    var isDarkTheme: Bool
    var cacheDirectoryName: String = SHARE_IMAGE_CACHE_DIR
    var reusesFilesAcrossPreviewSaveShare: Bool = true
}

func resolveShareImageRendererSpec(contentHeightPx: Float, pageMaxHeightPx: Float = 4000, includesFooter: Bool, isDarkTheme: Bool) -> ShareImageRendererSpec {
    let height = max(contentHeightPx, 1)
    let maxHeight = max(pageMaxHeightPx, 1)
    let pages = max(Int(ceil(height / maxHeight)), 1)
    return ShareImageRendererSpec(pageCount: pages, pageWidth: SHARE_IMAGE_PAGE_WIDTH, pageMaxHeight: Int(maxHeight), includesFooter: includesFooter, isDarkTheme: isDarkTheme)
}

func resolveShareImagePageRanges(contentHeightPx: Float, pageMaxHeightPx: Float) -> [(top: Float, height: Float)] {
    let height = max(contentHeightPx, 1)
    let pageHeight = max(pageMaxHeightPx, 1)
    var ranges: [(Float, Float)] = []
    var top: Float = 0
    while top < height {
        let h = min(pageHeight, height - top)
        ranges.append((top, h))
        top += pageHeight
    }
    return ranges
}

func shouldCleanupShareImageTempFilesAfterShareFinished(finished: Bool) -> Bool { finished }