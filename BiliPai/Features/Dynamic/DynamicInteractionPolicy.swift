import Foundation

/// 上游 dynamic/DynamicInteractionPolicy.kt 的 Swift 对照：动态评论分页结果应用门控、视频/番剧/专栏 Tab 收录判定与评论主体解析。
struct DynamicBasicCommentInput: Equatable {
    var commentType: Int = 0
    var commentIdStr: String = ""
    var ridStr: String = ""
}

struct DynamicMajorInteractionInput: Equatable {
    var type: String = ""
    var archiveAid: String? = nil
    var pgcAid: String? = nil
    var ugcSeasonAid: Int64? = nil
    var drawId: Int64? = nil
    var hasLive: Bool = false
    var hasOpus: Bool = false
    var hasDraw: Bool = false
    var hasArticle: Bool = false
    var hasPgc: Bool = false
    var hasArchive: Bool = false
    var hasUgcSeason: Bool = false
}

struct DynamicInteractionItemInput: Equatable {
    let idStr: String
    var type: String = ""
    var basic: DynamicBasicCommentInput? = nil
    var major: DynamicMajorInteractionInput? = nil

    init(idStr: String, type: String = "", basic: DynamicBasicCommentInput? = nil, major: DynamicMajorInteractionInput? = nil) {
        self.idStr = idStr
        self.type = type
        self.basic = basic
        self.major = major
    }
}

private func dynamicPositiveLongOrNil(_ raw: String?) -> Int64? {
    guard let raw = raw?.trimmingCharacters(in: .whitespacesAndNewlines), let value = Int64(raw), value > 0 else { return nil }
    return value
}

func shouldApplyDynamicCommentPageResult(activeRequestId: Int64, requestId: Int64, activeTarget: DynamicCommentTarget?, requestTarget: DynamicCommentTarget, activeSortMode: CommentSortMode, requestSortMode: CommentSortMode) -> Bool {
    activeRequestId == requestId && activeTarget == requestTarget && activeSortMode == requestSortMode
}

func resolveCommentTargetFromBasic(_ basic: DynamicBasicCommentInput?) -> DynamicCommentTarget? {
    guard let basic = basic, basic.commentType > 0 else { return nil }
    guard let oid = dynamicPositiveLongOrNil(basic.commentIdStr) ?? dynamicPositiveLongOrNil(basic.ridStr) else { return nil }
    return DynamicCommentTarget(oid: oid, type: basic.commentType)
}

func shouldIncludeDynamicItemInPgcTab(_ item: DynamicInteractionItemInput) -> Bool {
    let type = item.type.trimmingCharacters(in: .whitespacesAndNewlines)
    if type == "DYNAMIC_TYPE_PGC" || type == "DYNAMIC_TYPE_PGC_UNION" { return true }
    let major = item.major
    return major?.type == "MAJOR_TYPE_PGC" || major?.hasPgc == true
}

func shouldIncludeDynamicItemInVideoTab(_ item: DynamicInteractionItemInput) -> Bool {
    let type = item.type.trimmingCharacters(in: .whitespacesAndNewlines)
    if type == "DYNAMIC_TYPE_AV" || type == "DYNAMIC_TYPE_UGC_SEASON" { return true }
    let major = item.major
    return (major?.hasArchive == true || major?.hasUgcSeason == true) && !shouldIncludeDynamicItemInPgcTab(item)
}

func shouldIncludeDynamicItemInArticleTab(_ item: DynamicInteractionItemInput) -> Bool {
    let type = item.type.trimmingCharacters(in: .whitespacesAndNewlines)
    if type == "DYNAMIC_TYPE_ARTICLE" || type == "DYNAMIC_TYPE_DRAW" || type == "DYNAMIC_TYPE_WORD" { return true }
    let major = item.major
    return major?.hasOpus == true || major?.hasDraw == true || major?.hasArticle == true
}

func isDynamicCommentSupported(_ item: DynamicInteractionItemInput) -> Bool {
    let type = item.type.trimmingCharacters(in: .whitespacesAndNewlines)
    if type == "DYNAMIC_TYPE_FORWARD" { return true }
    if resolveCommentTargetFromBasic(item.basic) != nil { return true }
    let major = item.major
    if type == "DYNAMIC_TYPE_LIVE" || major?.type == "MAJOR_TYPE_LIVE" || major?.hasLive == true { return false }
    return true
}

/// 动态 API 显式给出的 basic.comment_id_str + basic.comment_type 优先于展示形态推断（例如 OPUS 图片动态仍可能是 reply type 11）。
func resolveDynamicCommentTarget(_ item: DynamicInteractionItemInput) -> DynamicCommentTarget? {
    let type = item.type.trimmingCharacters(in: .whitespacesAndNewlines)
    if type == "DYNAMIC_TYPE_FORWARD", let id = dynamicPositiveLongOrNil(item.idStr) {
        return DynamicCommentTarget(oid: id, type: 17)
    }
    if let basicTarget = resolveCommentTargetFromBasic(item.basic) { return basicTarget }
    let major = item.major
    switch major?.type ?? "" {
    case "MAJOR_TYPE_OPUS":
        guard let oid = dynamicPositiveLongOrNil(item.idStr) else { return nil }
        return DynamicCommentTarget(oid: oid, type: 17)
    case "MAJOR_TYPE_ARCHIVE":
        guard let aid = dynamicPositiveLongOrNil(major?.archiveAid) else { return nil }
        return DynamicCommentTarget(oid: aid, type: 1)
    case "MAJOR_TYPE_PGC":
        guard let aid = dynamicPositiveLongOrNil(major?.pgcAid) else { return nil }
        return DynamicCommentTarget(oid: aid, type: 1)
    case "MAJOR_TYPE_UGC_SEASON":
        guard let aid = major?.ugcSeasonAid, aid > 0 else { return nil }
        return DynamicCommentTarget(oid: aid, type: 1)
    case "MAJOR_TYPE_DRAW":
        guard let drawId = major?.drawId, drawId > 0 else { return nil }
        return DynamicCommentTarget(oid: drawId, type: 11)
    case "MAJOR_TYPE_LIVE":
        return nil
    default:
        break
    }
    if major?.hasLive == true { return nil }
    switch type {
    case "DYNAMIC_TYPE_AV", "DYNAMIC_TYPE_PGC", "DYNAMIC_TYPE_PGC_UNION", "DYNAMIC_TYPE_UGC_SEASON":
        let seasonAid: Int64? = (major?.ugcSeasonAid ?? 0) > 0 ? major?.ugcSeasonAid : nil
        guard let oid = dynamicPositiveLongOrNil(major?.archiveAid) ?? dynamicPositiveLongOrNil(major?.pgcAid) ?? seasonAid else { return nil }
        return DynamicCommentTarget(oid: oid, type: 1)
    default:
        return nil
    }
}