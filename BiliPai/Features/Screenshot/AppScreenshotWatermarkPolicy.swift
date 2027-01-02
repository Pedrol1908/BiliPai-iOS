import Foundation

/// 上游 screenshot/AppScreenshotWatermark.kt 的 Swift 对照：截图水印与全局提示（品牌名 BiliPai、提示冷却 1800ms、水印缓存前缀与 24h TTL、水印开关）。
let SCREENSHOT_WATERMARK_BRAND_NAME = "BiliPai"
let GLOBAL_SCREENSHOT_PROMPT_COOLDOWN_MS: Int64 = 1800
let SHARED_WATERMARK_PREFIX = "watermark_screenshot_"
let SHARED_WATERMARK_TTL_MS: Int64 = 24 * 60 * 60 * 1000

func shouldTriggerGlobalScreenshotPrompt(lastPromptAtMs: Int64, nowMs: Int64) -> Bool {
    lastPromptAtMs == 0 || nowMs - lastPromptAtMs >= GLOBAL_SCREENSHOT_PROMPT_COOLDOWN_MS
}

struct AppScreenshotWatermarkSpec: Equatable {
    var enabled: Bool
    var brandName: String = SCREENSHOT_WATERMARK_BRAND_NAME
    var opacity: Float
    var position: String = "BOTTOM_END"
    var cacheFileName: String
}

func resolveAppScreenshotWatermarkSpec(enabled: Bool, timestampMs: Int64) -> AppScreenshotWatermarkSpec {
    AppScreenshotWatermarkSpec(enabled: enabled, opacity: enabled ? 0.72 : 0, cacheFileName: "\(SHARED_WATERMARK_PREFIX)\(timestampMs).png")
}

func shouldEvictSharedWatermarkFile(createdAtMs: Int64, nowMs: Int64) -> Bool { nowMs - createdAtMs >= SHARED_WATERMARK_TTL_MS }