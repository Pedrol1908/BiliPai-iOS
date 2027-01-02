import Foundation

/// 上游 video/ui/components/SeekPreviewFilmstrip.kt 的 Swift 对照：精准拖动缩略图胶片带（最多缓存 6 张雪碧图、4 个主题色 0xBA141418/0xE60B0B0F/0xFF1C1C23/0xFF4FC3F7 与 // 雪碧图补 https:）。
let MAX_CACHED_FILMSTRIP_SHEETS = 6
let FILMSTRIP_PILL_BG_HEX: UInt32 = 0xBA141418
let FILMSTRIP_STRIP_BG_HEX: UInt32 = 0xE60B0B0F
let FILMSTRIP_TILE_PLACEHOLDER_HEX: UInt32 = 0xFF1C1C23
let FILMSTRIP_AB_LOOP_COLOR_HEX: UInt32 = 0xFF4FC3F7

func normalizeFilmstripSpriteUrl(_ rawUrl: String) -> String {
    rawUrl.hasPrefix("//") ? "https:" + rawUrl : rawUrl
}

func shouldEvictFilmstripSheetCache(currentSheetCount: Int) -> Bool { currentSheetCount > MAX_CACHED_FILMSTRIP_SHEETS }