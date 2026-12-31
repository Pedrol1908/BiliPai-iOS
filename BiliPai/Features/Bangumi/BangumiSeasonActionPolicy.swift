import Foundation

/// 上游 BangumiSeasonActionPolicy.kt 的 Swift 对照：番剧详情动作 seasonId、元信息 chip、限制标签与评论/弹幕权限。
struct BangumiActionArea: Equatable {
    var name: String = ""
}

struct BangumiActionPublish: Equatable {
    var pubTimeShow: String?
    var pubTime: String?
}

struct BangumiActionNewEp: Equatable {
    var desc: String?
}

struct BangumiActionRights: Equatable {
    var isPreview: Int?
    var areaLimit: Int?
    var allowDownload: Int?
    var allowReview: Int?
    var allowDanmaku: Int?
}

struct BangumiActionPayment: Equatable {
    var tip: String = ""
    var price: String = ""
    var vipPrice: String = ""
    var promotion: String = ""
    var vipPromotion: String = ""
}

struct BangumiActionUserStatus: Equatable {
    var vip: Int?
}

struct BangumiActionDetail: Equatable {
    var seasonTypeName: String = ""
    var publish: BangumiActionPublish?
    var areas: [BangumiActionArea]?
    var styles: [String]?
    var newEp: BangumiActionNewEp?
    var rights: BangumiActionRights?
    var payment: BangumiActionPayment?
    var userStatus: BangumiActionUserStatus?
}

struct BangumiActionSection: Equatable {
    var title: String = ""
}

enum BangumiSeasonActionPolicy {
    private static func nonBlank(_ value: String?) -> String? {
        guard let value = value?.trimmingCharacters(in: .whitespacesAndNewlines), !value.isEmpty else { return nil }
        return value
    }

    private static func uniquePreservingOrder(_ values: [String]) -> [String] {
        var seen = Set<String>()
        var result: [String] = []
        for value in values where seen.insert(value).inserted { result.append(value) }
        return result
    }

    static func resolveBangumiActionSeasonId(routeSeasonId: Int64, detailSeasonId: Int64) -> Int64 {
        detailSeasonId > 0 ? detailSeasonId : routeSeasonId
    }

    static func resolveBangumiDetailMetaChips(detail: BangumiActionDetail) -> [String] {
        var chips: [String] = []
        if let typeName = nonBlank(detail.seasonTypeName) { chips.append(detail.seasonTypeName.isEmpty ? typeName : detail.seasonTypeName) }
        if let publishShow = nonBlank(detail.publish?.pubTimeShow) {
            chips.append(detail.publish?.pubTimeShow ?? publishShow)
        } else if let pubTime = nonBlank(detail.publish?.pubTime) {
            chips.append(detail.publish?.pubTime ?? pubTime)
        }
        let areaNames = (detail.areas ?? []).compactMap { nonBlank($0.name) }.prefix(2)
        chips.append(contentsOf: areaNames)
        let styleNames = (detail.styles ?? []).filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }.prefix(3)
        chips.append(contentsOf: styleNames)
        if let newEpDesc = nonBlank(detail.newEp?.desc) { chips.append(detail.newEp?.desc ?? newEpDesc) }
        return uniquePreservingOrder(chips)
    }

    static func resolveBangumiRestrictionLabels(detail: BangumiActionDetail) -> [String] {
        var labels: [String] = []
        let rights = detail.rights
        if rights?.isPreview == 1 { labels.append("试看") }
        if rights?.areaLimit == 1 { labels.append("地区受限") }
        if rights?.allowDownload == 0 { labels.append("不可下载") }
        if rights?.allowReview == 0 { labels.append("暂不可点评") }
        if rights?.allowDanmaku == 0 { labels.append("无弹幕") }
        if let payment = detail.payment {
            if !payment.tip.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                labels.append(payment.tip)
            } else if !payment.price.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                labels.append("付费 " + payment.price)
            } else if !payment.vipPrice.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                labels.append("大会员 " + payment.vipPrice)
            } else if !payment.promotion.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                labels.append(payment.promotion)
            } else if !payment.vipPromotion.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                labels.append(payment.vipPromotion)
            }
        }
        if detail.userStatus?.vip == 1 { labels.append("大会员") }
        return uniquePreservingOrder(labels.filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty })
    }

    static func canReviewBangumi(mediaId: Int64, rights: BangumiActionRights?) -> Bool {
        mediaId > 0 && (rights?.allowReview ?? 1) != 0
    }

    static func canShowBangumiDanmaku(rights: BangumiActionRights?) -> Bool {
        (rights?.allowDanmaku ?? 1) != 0
    }

    static func resolveBangumiSectionTitle(section: BangumiActionSection, fallbackIndex: Int) -> String {
        if !section.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return section.title }
        return "扩展内容 " + String(fallbackIndex + 1)
    }
}