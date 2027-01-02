import Foundation

/// 上游 personal/CompletionKeepsakeCardRenderer.kt 的 Swift 对照：完赛纪念卡渲染（1080 宽、Pictures/BiliPai 保存、日期格式 yyyy.MM.dd、保存与分享文件复用、取消透传）。
let COMPLETION_KEEPSAKE_CARD_WIDTH = 1080
let COMPLETION_KEEPSAKE_RELATIVE_PATH = "Pictures/BiliPai"
let COMPLETION_KEEPSAKE_DATE_FORMAT = "yyyy.MM.dd"

struct CompletionKeepsakeCardRendererSpec: Equatable {
    var width: Int = COMPLETION_KEEPSAKE_CARD_WIDTH
    var height: Int
    var relativePath: String = COMPLETION_KEEPSAKE_RELATIVE_PATH
    var dateLabel: String
    var sharesRenderedFile: Bool = true
    var preservesOriginalBytes: Bool = true
}

func resolveCompletionKeepsakeCardRendererSpec(timestampMillis: Int64, aspectRatio: Float = 3.0 / 4.0) -> CompletionKeepsakeCardRendererSpec {
    let date = Date(timeIntervalSince1970: Double(timestampMillis) / 1000)
    let formatter = DateFormatter()
    formatter.dateFormat = COMPLETION_KEEPSAKE_DATE_FORMAT
    formatter.locale = Locale(identifier: "en_US_POSIX")
    let height = Int(Float(COMPLETION_KEEPSAKE_CARD_WIDTH) / max(aspectRatio, 0.1))
    return CompletionKeepsakeCardRendererSpec(height: max(height, 1), dateLabel: formatter.string(from: date))
}

func shouldPropagateCompletionKeepsakeRenderCancellation() -> Bool { true }