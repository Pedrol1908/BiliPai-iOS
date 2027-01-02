import Foundation

/// 上游 video/postcard/VideoPostcardRenderer.kt 的 Swift 对照：台词明信片渲染与落盘（渲染宽度 1200px、帧解码最长边 1440px、模板 CINEMA/POLAROID/ATMOSPHERE 三分派，异常记日志返回空并回收源帧；相册保存文件名 Postcard_{清洗标题}_{yyyyMMdd-HHmmss}.png，标题非法字符与控制在替换为下划线、去空白空则 BiliPai、最多 40 字，MIME image/png；API29+ 先置 IS_PENDING=1 与相对路径 Pictures/BiliPai/Postcards，写入失败删除记录返回空，成功后置 0；分享文件写入 cache/shared_images/postcard_ 前缀临时 png，仅保留最近 4 个更早清理，经 {packageName}.fileprovider 提供 URI）。
let POSTCARD_WIDTH_PX = 1200
let POSTCARD_FRAME_DECODE_MAX_SIDE_PX = 1440
let POSTCARD_RELATIVE_PATH = "Pictures/BiliPai/Postcards"
let POSTCARD_DATE_PATTERN = "yyyy.MM.dd"
let POSTCARD_FILE_TIME_PATTERN = "yyyyMMdd-HHmmss"
let POSTCARD_TITLE_MAX_CHARS = 40
let POSTCARD_TITLE_FALLBACK = "BiliPai"
let POSTCARD_SHARE_DIR_NAME = "shared_images"
let POSTCARD_SHARE_FILE_PREFIX = "postcard_"
let POSTCARD_SHARE_KEEP_COUNT = 4
let POSTCARD_MIME_PNG = "image/png"
let POSTCARD_TEMPLATES = ["CINEMA", "POLAROID", "ATMOSPHERE"]

func resolvePostcardSafeTitleSpec(_ videoTitle: String) -> String {
    let invalid = CharacterSet(charactersIn: "\\/:*?\"<>|").union(.controlCharacters)
    var cleaned = String(videoTitle.unicodeScalars.map { invalid.contains($0) ? "_" : String($0) }.joined())
    cleaned = cleaned.trimmingCharacters(in: .whitespacesAndNewlines)
    if cleaned.isEmpty { cleaned = POSTCARD_TITLE_FALLBACK }
    return String(cleaned.prefix(POSTCARD_TITLE_MAX_CHARS))
}

func resolvePostcardFileNameSpec(videoTitle: String, timePart: String) -> String {
    "Postcard_\(resolvePostcardSafeTitleSpec(videoTitle))_\(timePart).png"
}

func resolvePostcardTemplateKindSpec(template: String) -> String {
    POSTCARD_TEMPLATES.contains(template) ? template : "CINEMA"
}

func resolvePostcardShareCleanupCountSpec(existingCount: Int) -> Int {
    max(existingCount - POSTCARD_SHARE_KEEP_COUNT, 0)
}

func resolvePostcardShareFilePrefixSpec() -> String {
    POSTCARD_SHARE_FILE_PREFIX
}

func resolvePostcardShareDirNameSpec() -> String {
    POSTCARD_SHARE_DIR_NAME
}

func resolvePostcardProviderAuthoritySpec(packageName: String) -> String {
    packageName + ".fileprovider"
}

func shouldMarkPostcardPendingSpec(sdkInt: Int, pending: Bool) -> Bool {
    sdkInt >= 29 && pending
}

func resolvePostcardGalleryRelativePathSpec() -> String {
    POSTCARD_RELATIVE_PATH
}

func shouldDeletePostcardOnWriteFailureSpec(wrote: Bool) -> Bool {
    !wrote
}

func resolvePostcardSourceDecodeFailureSpec() -> Bool {
    true
}

func resolvePostcardRenderWidthPxSpec() -> Int {
    POSTCARD_WIDTH_PX
}

func resolvePostcardFrameDecodeMaxSidePxSpec() -> Int {
    POSTCARD_FRAME_DECODE_MAX_SIDE_PX
}

func shouldSavePostcardPngQualityFullSpec() -> Bool {
    true
}

func resolvePostcardGalleryMimeSpec() -> String {
    POSTCARD_MIME_PNG
}

func shouldRecyclePostcardSourceFrameSpec() -> Bool {
    true
}

func resolvePostcardShareTempPrefixSpec() -> String {
    "postcard_"
}

func resolvePostcardShareTempExtensionSpec() -> String {
    ".png"
}

func resolvePostcardDatePatternSpec() -> String {
    POSTCARD_DATE_PATTERN
}

func resolvePostcardSortCleanupOrderSpec() -> String {
    "lastModifiedDescending"
}