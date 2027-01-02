import Foundation

/// 上游 video/ui/components/PiliPlusDanmakuSendIcon.kt 的 Swift 对照：PiliPlus 弹幕发送图标（电视 + 弹幕与发送箭头组合，区别于设置齿轮/开关标记；固定内容描述与尺寸）。
struct PiliPlusDanmakuSendIconSpec: Equatable {
    var sizeDp: Float = 24
    var iconFontName: String = "piliplus_custom_icons"
    var contentDescription: String = "发弹幕"
    var usesTvAndSendArrowMotif: Bool = true
    var clearsSemanticsAfterDescription: Bool = true
}

func resolvePiliPlusDanmakuSendIconSpec(sizeDp: Float = 24) -> PiliPlusDanmakuSendIconSpec {
    var spec = PiliPlusDanmakuSendIconSpec()
    spec.sizeDp = max(sizeDp, 0)
    return spec
}

func resolvePiliPlusDanmakuSendIconContentDescription(_ raw: String?) -> String {
    let trimmed = raw?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return trimmed.isEmpty ? "发弹幕" : trimmed
}