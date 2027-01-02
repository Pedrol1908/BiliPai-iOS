import Foundation

/// 上游 home/components/cards/VideoCardCoverColorStore.kt 的 Swift 对照：封面代表色提取（并发 2 路信号量、LRU 缓存、HCT 取色、RGB565 禁用、取消透传）。
let VIDEO_COVER_COLOR_PARALLELISM: Int = 2
let VIDEO_COVER_COLOR_LRU_MAX_ENTRIES: Int = 64

struct VideoCardCoverColorSpec: Equatable {
    var coverUrl: String
    var dominantColorArgb: UInt32?
    var cached: Bool
    var maxParallelism: Int = VIDEO_COVER_COLOR_PARALLELISM
    var allowsRgb565: Bool = false
}

func resolveVideoCardCoverColorSpec(coverUrl: String, dominantArgb: UInt32?, fromCache: Bool) -> VideoCardCoverColorSpec {
    VideoCardCoverColorSpec(coverUrl: coverUrl, dominantColorArgb: dominantArgb, cached: fromCache)
}

func resolveVideoCoverColorLruCapacity(_ requested: Int) -> Int {
    min(max(requested, 1), 256)
}

func shouldPropagateVideoCoverColorCancellation() -> Bool { true }
func shouldDisableRgb565ForCoverColorExtraction() -> Bool { true }