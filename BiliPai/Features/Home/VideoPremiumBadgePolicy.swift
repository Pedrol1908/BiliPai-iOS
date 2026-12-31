import Foundation

/// 上游 VideoPremiumBadgePolicy.kt 的 Swift 对照：视频付费/充电专属角标。
struct VideoRightsFlags: Equatable {
    var ugcPay: Int = 0
    var ugcPayPreview: Int = 0
    var pay: Int = 0
    var arcPay: Int = 0
}

enum VideoPremiumBadgePolicy {
    static func resolveVideoPremiumBadgeLabel(rights: VideoRightsFlags?) -> String? {
        guard let rights else { return nil }
        if rights.ugcPay > 0 || rights.ugcPayPreview > 0 { return "充电专属" }
        if rights.pay > 0 || rights.arcPay > 0 { return "付费" }
        return nil
    }

    static func resolveVideoPremiumBadgeLabel(isChargingArc: Bool, isUpowerExclusive: Bool, isUpowerExclusiveWithQa: Bool, elecArcType: Int, chargingPayLevel: Int?, badgeTexts: [String], rights: VideoRightsFlags?) -> String? {
        if isChargingArc || isUpowerExclusive || isUpowerExclusiveWithQa || elecArcType == 1 || chargingPayLevel != nil || badgeTexts.contains(where: { $0.contains("充电") }) {
            return "充电专属"
        }
        return resolveVideoPremiumBadgeLabel(rights: rights)
    }
}