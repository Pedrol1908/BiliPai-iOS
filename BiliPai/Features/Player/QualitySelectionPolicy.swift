import Foundation

/// 上游 QualitySelectionPolicy.kt 的 Swift 对照：清晰度不可用原因文案。
enum QualitySelectionPolicy {
    static func qualityUnavailableReason(qualityId: Int, playableQualityIds: [Int], isLoggedIn: Bool, isVip: Bool) -> String? {
        if qualityId > 0 && playableQualityIds.contains(qualityId) { return nil }
        if (qualityId == 100 || qualityId >= 112) && !isVip { return "需要大会员" }
        if qualityId >= 80 && !isLoggedIn { return "登录后可用" }
        return "当前视频不可切换"
    }
}