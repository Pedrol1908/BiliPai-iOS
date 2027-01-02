import Foundation

/// 上游 settings/DonationQrSaver.kt 的 Swift 对照：赞赏码以原始 JPEG 字节写入相册（Pictures/BiliPai，不受自定义图片目录影响，失败清理、取消透传）。
struct DonationQrSaveTarget: Equatable {
    var displayName: String
    var mimeType: String
    var relativePath: String
    var dateTakenMillis: Int64
    var isPendingOnQ: Bool
}

func resolveDonationQrSaveTarget(timestampMillis: Int64, sdkInt: Int) -> DonationQrSaveTarget {
    DonationQrSaveTarget(displayName: "BiliPai_Support_\(timestampMillis).jpg", mimeType: "image/jpeg", relativePath: "Pictures/BiliPai", dateTakenMillis: timestampMillis, isPendingOnQ: sdkInt >= 29)
}

/// 取消必须透传，只有普通失败才返回 false 并清理未完成条目。
func resolveDonationQrSaveOutcome(cancelled: Bool, succeeded: Bool) -> String {
    if cancelled { return "CANCELLED" }
    return succeeded ? "SUCCESS" : "FAILED"
}

func shouldUseCustomDonationQrDirectory() -> Bool { false }