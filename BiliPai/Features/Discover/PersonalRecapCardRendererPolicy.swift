import Foundation

/// 上游 list/PersonalRecapCardRenderer.kt 的 Swift 对照：年度回顾分享卡渲染（1080 宽、Pictures/BiliPai/Recap 保存路径、yyyy.MM.dd 日期、文件复用与取消透传）。
let RECAP_CARD_WIDTH_PX = 1080
let RECAP_CARD_RELATIVE_PATH = "Pictures/BiliPai/Recap"
let RECAP_CARD_DATE_FORMAT = "yyyy.MM.dd"

struct PersonalRecapCardRendererSpec: Equatable {
    var width: Int = RECAP_CARD_WIDTH_PX
    var height: Int
    var relativePath: String = RECAP_CARD_RELATIVE_PATH
    var dateLabel: String
    var reusesFilesAcrossPreviewSaveShare: Bool = true
}

func resolvePersonalRecapCardRendererSpec(timestampMillis: Int64, aspectRatio: Float = 3.0 / 4.0) -> PersonalRecapCardRendererSpec {
    let date = Date(timeIntervalSince1970: Double(timestampMillis) / 1000)
    let formatter = DateFormatter()
    formatter.dateFormat = RECAP_CARD_DATE_FORMAT
    formatter.locale = Locale(identifier: "en_US_POSIX")
    return PersonalRecapCardRendererSpec(height: max(Int(Float(RECAP_CARD_WIDTH_PX) / max(aspectRatio, 0.1)), 1), dateLabel: formatter.string(from: date))
}

func shouldPropagatePersonalRecapCardCancellation() -> Bool { true }