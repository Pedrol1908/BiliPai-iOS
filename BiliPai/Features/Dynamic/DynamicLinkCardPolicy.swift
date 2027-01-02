import Foundation

/// 上游 dynamic/components/DynamicLinkCardPolicy.kt 的 Swift 对照：动态附加内容（通用/投稿/商品/预约/投票/赛事/充电抽奖）统一卡片映射与预约/赛事 UI 解析。
let LINK_CARD_TYPE_COMMON = "LINK_CARD_TYPE_COMMON"
let LINK_CARD_TYPE_UGC = "LINK_CARD_TYPE_UGC"
let LINK_CARD_TYPE_GOODS = "LINK_CARD_TYPE_GOODS"
let LINK_CARD_TYPE_RESERVE = "LINK_CARD_TYPE_RESERVE"
let LINK_CARD_TYPE_VOTE = "LINK_CARD_TYPE_VOTE"
let LINK_CARD_TYPE_MATCH = "LINK_CARD_TYPE_MATCH"
let LINK_CARD_TYPE_UPOWER_LOTTERY = "LINK_CARD_TYPE_UPOWER_LOTTERY"

struct DynamicCardButtonInput: Equatable {
    var status: Int = 0
    var checkText: String = ""
    var uncheckText: String = ""
    var jumpStyleText: String = ""
    var jumpUrl: String = ""
    var type: Int = 0
    var disable: Int = 0
}

struct DynamicAdditionalCommonInput: Equatable {
    var idStr: String = ""
    var title: String = ""
    var desc: String = ""
    var desc1: String = ""
    var desc2: String = ""
    var cover: String = ""
    var jumpUrl: String = ""
}

struct DynamicAdditionalUgcInput: Equatable {
    var title: String = ""
    var descSecond: String = ""
    var cover: String = ""
    var jumpUrl: String = ""
}

struct DynamicAdditionalGoodsItemInput: Equatable {
    var name: String = ""
    var price: String = ""
    var brief: String = ""
    var cover: String = ""
    var jumpUrl: String = ""
    var jumpDesc: String = ""
}

struct DynamicAdditionalGoodsInput: Equatable {
    var headText: String = ""
    var jumpUrl: String = ""
    var items: [DynamicAdditionalGoodsItemInput] = []
}

struct DynamicAdditionalReserveInput: Equatable {
    var rid: Int64 = 0
    var title: String = ""
    var desc1Text: String = ""
    var desc2Text: String = ""
    var desc3Text: String = ""
    var desc3JumpUrl: String = ""
    var jumpUrl: String = ""
    var state: Int = 0
    var reserveTotal: Int = 0
    var button: DynamicCardButtonInput? = nil
}

struct DynamicAdditionalVoteInput: Equatable {
    var voteId: Int64 = 0
    var title: String = ""
    var desc: String = ""
    var joinNum: Int = 0
}

struct DynamicMatchInfoTeamInput: Equatable {
    var name: String = ""
    var pic: String = ""
    var score: String = ""
}

struct DynamicMatchInfoInput: Equatable {
    var title: String = ""
    var subTitle: String = ""
    var centerTop: [String] = []
    var centerBottom: String = ""
    var leftTeam: DynamicMatchInfoTeamInput? = nil
    var rightTeam: DynamicMatchInfoTeamInput? = nil
}

struct DynamicAdditionalMatchInput: Equatable {
    var title: String = ""
    var subTitle: String = ""
    var cover: String = ""
    var jumpUrl: String = ""
    var matchInfo: DynamicMatchInfoInput? = nil
}

struct DynamicAdditionalUpowerLotteryInput: Equatable {
    var rid: Int64 = 0
    var title: String = ""
    var descText: String = ""
    var hintText: String = ""
    var jumpUrl: String = ""
    var button: DynamicCardButtonInput? = nil
}

struct DynamicAdditionalInput: Equatable {
    var type: String = ""
    var common: DynamicAdditionalCommonInput? = nil
    var ugc: DynamicAdditionalUgcInput? = nil
    var goods: DynamicAdditionalGoodsInput? = nil
    var reserve: DynamicAdditionalReserveInput? = nil
    var vote: DynamicAdditionalVoteInput? = nil
    var match: DynamicAdditionalMatchInput? = nil
    var upowerLottery: DynamicAdditionalUpowerLotteryInput? = nil
}

struct DynamicLinkCardModel: Equatable {
    var type: String
    var oid: String = ""
    var title: String = ""
    var description: String = ""
    var label: String = ""
    var cover: String = ""
    var jumpUrl: String = ""
    var badgeText: String = ""
    var goodsItem: DynamicAdditionalGoodsItemInput? = nil
    var reserve: DynamicAdditionalReserveInput? = nil
    var match: DynamicAdditionalMatchInput? = nil
}

func normalizeLinkCardCover(_ cover: String) -> String {
    let trimmed = cover.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.hasPrefix("//") { return "https:" + trimmed }
    return trimmed
}

func resolveDynamicCardButtonText(_ button: DynamicCardButtonInput?) -> String {
    guard let button = button else { return "" }
    let primary = button.status == 2 ? button.checkText : button.uncheckText
    if !primary.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return primary }
    return button.jumpStyleText
}

func reserveDescription(_ reserve: DynamicAdditionalReserveInput) -> String {
    [reserve.desc1Text, reserve.desc2Text, reserve.desc3Text].filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }.joined(separator: " · ")
}

func resolveDynamicLinkCard(_ additional: DynamicAdditionalInput?) -> DynamicLinkCardModel? {
    guard let additional = additional else { return nil }
    var card: DynamicLinkCardModel? = nil
    switch additional.type {
    case "ADDITIONAL_TYPE_COMMON":
        if let common = additional.common {
            card = DynamicLinkCardModel(type: LINK_CARD_TYPE_COMMON, oid: common.idStr, title: common.title, description: [common.desc, common.desc1, common.desc2].filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }.joined(separator: "\n"), cover: normalizeLinkCardCover(common.cover), jumpUrl: common.jumpUrl)
        }
    case "ADDITIONAL_TYPE_UGC":
        if let ugc = additional.ugc {
            card = DynamicLinkCardModel(type: LINK_CARD_TYPE_UGC, title: ugc.title, description: ugc.descSecond, cover: normalizeLinkCardCover(ugc.cover), jumpUrl: ugc.jumpUrl)
        }
    case "ADDITIONAL_TYPE_GOODS":
        if let goods = additional.goods, let item = goods.items.first {
            var normalizedItem = item
            normalizedItem.cover = normalizeLinkCardCover(item.cover)
            card = DynamicLinkCardModel(type: LINK_CARD_TYPE_GOODS, title: item.name.isEmpty ? goods.headText : item.name, description: item.price.isEmpty ? item.brief : item.price, label: goods.headText, cover: normalizedItem.cover, jumpUrl: item.jumpUrl.isEmpty ? goods.jumpUrl : item.jumpUrl, badgeText: item.jumpDesc, goodsItem: normalizedItem)
        }
    case "ADDITIONAL_TYPE_RESERVE":
        if let reserve = additional.reserve {
            card = DynamicLinkCardModel(type: LINK_CARD_TYPE_RESERVE, oid: reserve.rid > 0 ? String(reserve.rid) : "", title: reserve.title.isEmpty ? "预约" : reserve.title, description: reserveDescription(reserve), jumpUrl: reserve.jumpUrl.isEmpty ? (reserve.button?.jumpUrl ?? "") : reserve.jumpUrl, badgeText: resolveDynamicCardButtonText(reserve.button), reserve: reserve)
        }
    case "ADDITIONAL_TYPE_VOTE":
        if let vote = additional.vote {
            let title = !vote.title.isEmpty ? vote.title : (!vote.desc.isEmpty ? vote.desc : "投票")
            card = DynamicLinkCardModel(type: LINK_CARD_TYPE_VOTE, oid: vote.voteId > 0 ? String(vote.voteId) : "", title: title, description: vote.joinNum > 0 ? "\(vote.joinNum) 人参与" : "")
        }
    case "ADDITIONAL_TYPE_MATCH":
        if let match = additional.match {
            let title = !match.title.isEmpty ? match.title : (match.matchInfo?.title ?? "")
            let subtitle = !match.subTitle.isEmpty ? match.subTitle : (match.matchInfo?.subTitle ?? "")
            card = DynamicLinkCardModel(type: LINK_CARD_TYPE_MATCH, title: title, description: subtitle, label: "赛事", cover: normalizeLinkCardCover(match.cover), jumpUrl: match.jumpUrl, match: match)
        }
    case "ADDITIONAL_TYPE_UPOWER_LOTTERY":
        if let lottery = additional.upowerLottery {
            card = DynamicLinkCardModel(type: LINK_CARD_TYPE_UPOWER_LOTTERY, oid: lottery.rid > 0 ? String(lottery.rid) : "", title: lottery.title.isEmpty ? "充电专属抽奖" : lottery.title, description: [lottery.descText, lottery.hintText].filter { !$0.isEmpty }.joined(separator: " · "), label: "充电专属抽奖", jumpUrl: lottery.jumpUrl.isEmpty ? (lottery.button?.jumpUrl ?? "") : lottery.jumpUrl, badgeText: resolveDynamicCardButtonText(lottery.button))
        }
    default:
        return nil
    }
    guard var result = card else { return nil }
    if result.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && result.cover.isEmpty && result.jumpUrl.isEmpty { return nil }
    result.title = result.title.trimmingCharacters(in: .whitespacesAndNewlines)
    return result
}

/// 预约与取消共用 uncheck 的禁用标记；跳转按钮不受预约操作限制。
func resolveReserveActionEnabled(card: DynamicLinkCardModel) -> Bool {
    guard let button = card.reserve?.button else { return false }
    return !button.jumpUrl.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || button.disable != 1
}

struct DynamicReserveUi: Equatable {
    var actionJumpUrl: String
    var descriptionJumpUrl: String
    var actionEnabled: Bool
    var dynamicId: String
    var reserveId: Int64
    var currentButtonStatus: Int
    var reserveTotal: Int
    var buttonType: Int
    var title: String
}

func resolveDynamicReserveUi(card: DynamicLinkCardModel, dynamicId: String) -> DynamicReserveUi? {
    guard let reserve = card.reserve, reserve.rid > 0, reserve.state != -1 else { return nil }
    let button = reserve.button
    return DynamicReserveUi(actionJumpUrl: button?.jumpUrl ?? "", descriptionJumpUrl: reserve.desc3JumpUrl, actionEnabled: resolveReserveActionEnabled(card: card), dynamicId: dynamicId, reserveId: reserve.rid, currentButtonStatus: button?.status ?? 0, reserveTotal: reserve.reserveTotal, buttonType: button?.type ?? 0, title: reserve.title)
}

struct DynamicLinkCardTeam: Equatable {
    var name: String
    var logoUrl: String
    var score: String
}

struct DynamicMatchUi: Equatable {
    var centerLabel: String
    var teams: [DynamicLinkCardTeam]
}

func resolveDynamicMatchUi(card: DynamicLinkCardModel) -> DynamicMatchUi? {
    guard let match = card.match, let info = match.matchInfo else { return nil }
    let teams = [info.leftTeam, info.rightTeam].compactMap { $0 }.filter { !$0.name.isEmpty || !$0.pic.isEmpty }.map { DynamicLinkCardTeam(name: $0.name, logoUrl: $0.pic, score: $0.score) }
    var centerParts: [String] = []
    let top = info.centerTop.filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }.joined(separator: " ")
    if !top.isEmpty { centerParts.append(top) }
    if !info.centerBottom.isEmpty { centerParts.append(info.centerBottom) }
    let centerLabel = centerParts.joined(separator: " · ")
    if teams.count != 2 && centerLabel.isEmpty { return nil }
    return DynamicMatchUi(centerLabel: centerLabel, teams: teams)
}

/// 投票卡片用 oid 承载 vote_id，点整卡打开投票弹窗。
func resolveDynamicLinkCardVoteId(_ card: DynamicLinkCardModel) -> Int64? {
    guard card.type == LINK_CARD_TYPE_VOTE, let value = Int64(card.oid), value > 0 else { return nil }
    return value
}