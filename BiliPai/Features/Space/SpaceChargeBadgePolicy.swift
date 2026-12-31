import Foundation

/// 上游 SpaceChargeBadgePolicy.kt 的 Swift 对照：空间视频充电专属角标判定。
enum SpaceChargeBadgePolicy {
    static func resolveSpaceVideoChargeBadgeLabel(isChargingArc: Bool, isUpowerExclusive: Bool, isUpowerExclusiveWithQa: Bool, elecArcType: Int, isUgcpay: Bool, ugcPay: Int, ugcPayPreview: Int) -> String? {
        if isChargingArc || isUpowerExclusive || isUpowerExclusiveWithQa || elecArcType == 1 || isUgcpay || ugcPay > 0 || ugcPayPreview > 0 {
            return "充电专属"
        }
        return nil
    }
}