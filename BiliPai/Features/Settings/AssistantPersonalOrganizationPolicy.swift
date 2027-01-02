import Foundation

/// 上游 settings/AssistantPersonalOrganizationPolicy.kt 的 Swift 对照：AI 个人整理计划模型（收藏归类/关注分组）、参数解析、安全拒绝与结果判定。
let MAX_PERSONAL_ORG_ITEMS_PER_PLAN = 6
private let personalOrgBvidRegex = try! NSRegularExpression(pattern: "^BV[0-9A-Za-z]{6,16}$")

enum PersonalOrganizationActionKind: String, CaseIterable, Equatable {
    case addVideoToFavorite = "ADD_VIDEO_TO_FAVORITE"
    case setFollowGroup = "SET_FOLLOW_GROUP"

    var title: String { self == .addVideoToFavorite ? "归类到公开收藏夹" : "调整关注分组" }
    var badge: String { self == .addVideoToFavorite ? "收藏整理" : "关注分组" }
}

enum PersonalOrganizationPlanStatus: String, Equatable {
    case proposed = "PROPOSED", applied = "APPLIED", undone = "UNDONE"
}

struct PersonalOrganizationItem: Equatable {
    var itemKey: String
    var kind: PersonalOrganizationActionKind
    var targetLabel: String
    var currentStateLabel: String
    var proposedStateLabel: String
    var reason: String = ""
    var alreadyAtTarget: Bool = false
    var targetAid: Int64 = 0
    var targetBvid: String = ""
    var targetFolderId: Int64 = 0
    var targetMid: Int64 = 0
    var targetTagIds: [Int64] = []
    var previousTagIds: [Int64] = []
}

struct PersonalOrganizationPlan: Equatable {
    var planId: String = UUID().uuidString
    var items: [PersonalOrganizationItem]
    var summary: String = ""

    var actionableItems: [PersonalOrganizationItem] { items.filter { !$0.alreadyAtTarget } }
}

enum ProposePersonalOrganizationOutcome: Equatable {
    case proposed(PersonalOrganizationItem)
    case rejected(code: String, message: String)
}

struct PersonalOrganizationApplyResult: Equatable {
    var appliedItems: [PersonalOrganizationItem] = []
    var failedItems: [(item: PersonalOrganizationItem, message: String)] = []
    var abortedBySession: Bool = false

    var isFullSuccess: Bool { !appliedItems.isEmpty && failedItems.isEmpty && !abortedBySession }

    static func == (lhs: PersonalOrganizationApplyResult, rhs: PersonalOrganizationApplyResult) -> Bool {
        lhs.abortedBySession == rhs.abortedBySession && lhs.appliedItems == rhs.appliedItems && lhs.failedItems.count == rhs.failedItems.count
    }
}

func parsePersonalOrgActionKind(_ raw: String) -> PersonalOrganizationActionKind? {
    switch raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
    case "add_video_to_favorite", "add_to_favorite", "collect_to_favorite": return .addVideoToFavorite
    case "set_follow_group", "assign_follow_group", "update_follow_group": return .setFollowGroup
    default: return nil
    }
}

func parsePositiveIdList(_ raw: String) -> [Int64] {
    var seen = Set<Int64>()
    var result: [Int64] = []
    for token in raw.split(whereSeparator: { ",，; ".contains($0) }) {
        guard let value = Int64(token), value >= 0, seen.insert(value).inserted else { continue }
        result.append(value)
        if result.count == 5 { break }
    }
    return result
}

func isValidPersonalOrgBvid(_ bvid: String) -> Bool {
    let ns = bvid as NSString
    return personalOrgBvidRegex.firstMatch(in: bvid, options: [], range: NSRange(location: 0, length: ns.length)) != nil
}

struct PersonalFavoriteFolderInput: Equatable {
    var id: Int64 = 0
    var title: String = ""
    var isPrivate: Bool = false
    var containsVideo: Bool = false
}

func buildFavoriteOrganizationItem(bvid: String, targetAid: Int64, targetLabel: String, targetFolderId: Int64, ownedFolders: [PersonalFavoriteFolderInput], reason: String) -> ProposePersonalOrganizationOutcome {
    let cleanBvid = bvid.trimmingCharacters(in: .whitespacesAndNewlines)
    if targetAid <= 0 { return .rejected(code: "INVALID_VIDEO_ID", message: "无效的视频标识，请提供有效的 BV 号") }
    guard let folder = ownedFolders.first(where: { $0.id == targetFolderId }) else {
        return .rejected(code: "FOLDER_NOT_FOUND", message: "未找到编号为 \(targetFolderId) 的收藏夹")
    }
    if folder.isPrivate { return .rejected(code: "PRIVATE_FOLDER_FORBIDDEN", message: "安全策略禁止 AI 操作私密收藏夹") }
    let alreadyInFolder = folder.containsVideo
    let folderTitle = folder.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "公开收藏夹" : folder.title.trimmingCharacters(in: .whitespacesAndNewlines)
    let trimmedTarget = targetLabel.trimmingCharacters(in: .whitespacesAndNewlines)
    let displayTarget = trimmedTarget.isEmpty ? (cleanBvid.isEmpty ? "视频 #\(targetAid)" : cleanBvid) : String(trimmedTarget.prefix(60))
    let currentState = alreadyInFolder ? "已在「\(folderTitle)」中" : "未加入「\(folderTitle)」"
    let item = PersonalOrganizationItem(itemKey: "fav:\(targetAid):\(targetFolderId)", kind: .addVideoToFavorite, targetLabel: displayTarget, currentStateLabel: currentState, proposedStateLabel: "添加到公开收藏夹「\(folderTitle)」", reason: String(reason.trimmingCharacters(in: .whitespacesAndNewlines).prefix(120)), alreadyAtTarget: alreadyInFolder, targetAid: targetAid, targetBvid: cleanBvid, targetFolderId: targetFolderId)
    return .proposed(item)
}

struct PersonalFollowTagInput: Equatable {
    var id: Int64 = 0
    var name: String = ""
    var isDefault: Bool = false
}

/// 关注分组整理：仅允许操作非默认分组，且新分组集合与当前一致时标记 alreadyAtTarget。
func buildFollowGroupOrganizationItem(targetMid: Int64, targetLabel: String, currentTagIds: [Int64], targetTagIds: [Int64], availableTags: [PersonalFollowTagInput], reason: String) -> ProposePersonalOrganizationOutcome {
    if targetMid <= 0 { return .rejected(code: "INVALID_MID", message: "无效的 UP 主标识") }
    let normalizedProposed = Array(Set(targetTagIds)).sorted()
    let normalizedCurrent = Array(Set(currentTagIds)).sorted()
    let tagNames = availableTags.filter { normalizedProposed.contains($0.id) }.map { $0.name }
    let proposedLabel = tagNames.isEmpty ? "默认分组" : tagNames.joined(separator: "、")
    let currentNames = availableTags.filter { normalizedCurrent.contains($0.id) }.map { $0.name }
    let currentLabel = currentNames.isEmpty ? "默认分组" : currentNames.joined(separator: "、")
    let label = targetLabel.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "UP \(targetMid)" : String(targetLabel.trimmingCharacters(in: .whitespacesAndNewlines).prefix(60))
    let item = PersonalOrganizationItem(itemKey: "follow:\(targetMid)", kind: .setFollowGroup, targetLabel: label, currentStateLabel: currentLabel, proposedStateLabel: proposedLabel, reason: String(reason.trimmingCharacters(in: .whitespacesAndNewlines).prefix(120)), alreadyAtTarget: normalizedProposed == normalizedCurrent, targetMid: targetMid, targetTagIds: normalizedProposed, previousTagIds: normalizedCurrent)
    return .proposed(item)
}

func validatePersonalOrganizationPlan(_ items: [PersonalOrganizationItem]) -> (items: [PersonalOrganizationItem], error: String?) {
    if items.isEmpty { return ([], "没有可执行的整理项") }
    if items.count > MAX_PERSONAL_ORG_ITEMS_PER_PLAN { return ([], "单次整理计划最多 \(MAX_PERSONAL_ORG_ITEMS_PER_PLAN) 项") }
    var seen = Set<String>()
    var unique: [PersonalOrganizationItem] = []
    for item in items where seen.insert(item.itemKey).inserted { unique.append(item) }
    return (unique, nil)
}