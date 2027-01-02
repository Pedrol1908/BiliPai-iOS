import Foundation

/// 上游 dynamic/components/DrawGrid.kt 的 Swift 对照：动态图片九宫格（空列表不渲染；默认最多 9 张，详情传 null 不截断；列数 1/2/3 按 1、<=4、>4；间距 5dp、圆角 10dp；单图按宽度占比与宽高比（比例钳制 1/22..22，宽度占比 宽>1.5 满宽、1..1.5 或竖图高宽<1.5 取 2/3、其余 0.5；非法尺寸回退 2/3 与 1.0）；多图单元格 = (可用宽 - 间距*(列-1))/列 且至少 1px，1:1 裁剪，末行用空白撑齐；单图 FIT/多图 CROP；仅末张且总数大于展示数显示 +N 角标；源地址补全 https（http 升 https、// 补 https:、无协议补 https://）并按 .gif 判定动图；长图徽标需宽>=100 且 高/宽>2.2；预览打开期间原位图 alpha 0 且禁用点击；点击时惰性计算窗口矩形与全部图库矩形作为预览锚点；网络头带 B 站 referer、关闭淡入、内存缓存键为图片 URL）。
let DRAW_GRID_PREVIEW_MAX_IMAGES = 9
let DRAW_GRID_MAX_IMAGE_RATIO: Float = 22
let DRAW_GRID_SINGLE_WIDE_THRESHOLD: Float = 1.5
let DRAW_GRID_LONG_IMAGE_THRESHOLD: Float = 2.2
let DRAW_GRID_LONG_IMAGE_MIN_WIDTH = 100
let DRAW_GRID_SPACING_DP: Float = 5
let DRAW_GRID_CORNER_RADIUS_DP: Float = 10

func resolveDrawGridDisplayCountSpec(totalImages: Int, maxDisplayImages: Int?) -> Int {
    if totalImages <= 0 { return 0 }
    guard let maxImages = maxDisplayImages else { return totalImages }
    return min(totalImages, max(maxImages, 1))
}

func resolveDrawGridColumnCountSpec(displayCount: Int) -> Int {
    if displayCount <= 1 { return 1 }
    if displayCount <= 4 { return 2 }
    return 3
}

func resolveDrawGridCellSizePxSpec(availableWidthPx: Int, columns: Int, spacingPx: Int) -> Int {
    guard availableWidthPx > 0, columns > 0 else { return 0 }
    let usable = availableWidthPx - spacingPx * (columns - 1)
    return max(usable, 1) / columns
}

func shouldDrawGridShowMoreBadgeSpec(index: Int, displayCount: Int, totalCount: Int) -> Bool {
    index == displayCount - 1 && totalCount > displayCount
}

func resolveDrawGridScaleModeSpec(totalImages: Int) -> String {
    totalImages == 1 ? "FIT" : "CROP"
}

func shouldShowDrawGridLongImageBadgeSpec(width: Int, height: Int) -> Bool {
    if width <= 0 || height <= 0 { return false }
    if width < DRAW_GRID_LONG_IMAGE_MIN_WIDTH { return false }
    return Float(height) / Float(width) > DRAW_GRID_LONG_IMAGE_THRESHOLD
}

func resolveDrawGridSingleAspectRatioSpec(width: Int, height: Int) -> Float {
    if width <= 0 || height <= 0 { return 1 }
    let ratio = Float(width) / Float(height)
    return min(max(ratio, 1 / DRAW_GRID_MAX_IMAGE_RATIO), DRAW_GRID_MAX_IMAGE_RATIO)
}

func resolveDrawGridSingleWidthFractionSpec(width: Int, height: Int) -> Float {
    if width <= 0 || height <= 0 { return 2.0 / 3.0 }
    let ratioWh = Float(width) / Float(height)
    let ratioHw = Float(height) / Float(width)
    if ratioWh > DRAW_GRID_SINGLE_WIDE_THRESHOLD { return 1 }
    if ratioWh >= 1 || (height > width && ratioHw < DRAW_GRID_SINGLE_WIDE_THRESHOLD) { return 2.0 / 3.0 }
    return 0.5
}

func normalizeDrawGridImageUrlSpec(_ src: String) -> String {
    let raw = src.trimmingCharacters(in: .whitespacesAndNewlines)
    if raw.isEmpty { return "" }
    if raw.hasPrefix("https://") { return raw }
    if raw.hasPrefix("http://") { return raw.replacingOccurrences(of: "http://", with: "https://") }
    if raw.hasPrefix("//") { return "https:" + raw }
    return "https://" + raw
}

func isDrawGridGifSpec(imageUrl: String) -> Bool {
    imageUrl.lowercased().hasSuffix(".gif")
}

func resolveDrawGridSourceAlphaSpec(sourceHidden: Bool) -> Float {
    sourceHidden ? 0 : 1
}

func resolveDrawGridTailSpacersSpec(columns: Int, rowSize: Int) -> Int {
    max(columns - rowSize, 0)
}

func resolveDrawGridRowCountSpec(displayCount: Int, columns: Int) -> Int {
    guard columns > 0 else { return 0 }
    return (displayCount + columns - 1) / columns
}

func resolveDrawGridSingleTargetWidthPxSpec(availableWidthPx: Int, widthFraction: Float) -> Int {
    guard availableWidthPx > 0 else { return 0 }
    return max(Int((Float(availableWidthPx) * widthFraction).rounded()), 1)
}

func resolveDrawGridSingleTargetHeightPxSpec(targetWidthPx: Int, aspectRatio: Float) -> Int {
    guard targetWidthPx > 0, aspectRatio > 0 else { return 0 }
    return max(Int((Float(targetWidthPx) / aspectRatio).rounded()), 1)
}

func resolveDrawGridImageRequestKeySpec(imageUrl: String) -> String {
    imageUrl
}