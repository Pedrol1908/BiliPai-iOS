import Foundation

/// 上游 plugin/LocalSponsorDetector.kt 的 Swift 对照：本地空降片段检测（时间戳 mm:ss/hh:mm:ss 解析、广告/片头/片尾/互动/预告标签、评论 ±4s 聚类共识 >=2 或置顶或 >=50 赞、前 35% 且 <=150s 的片头空降、置信度 0.85/0.72/0.70 与 POI 1s 标记）。
let SPONSOR_TIMESTAMP_TOKEN_PATTERN = "(?<![\\d:])(\\d{1,3})[：:](\\d{2})(?:[：:](\\d{2}))?(?![\\d:])"
let SPONSOR_RANGE_SEPARATOR_PATTERN = "(?<![\\d:])(\\d{1,3})[：:](\\d{2})(?:[：:](\\d{2}))?\\s*(?:-|~|～|—|–|至|到|->|→)\\s*(\\d{1,3})[：:](\\d{2})(?:[：:](\\d{2}))?(?![\\d:])"
let SPONSOR_LABEL_PATTERN = "(?i)(恰饭|硬广|软广|商单|金主|赞助|商业推广|品牌合作|广告时间|推广时间|好物推荐|带货|sponsor|paid\\s*promotion|ad\\s*break)"
let SHORT_SPONSOR_LABEL_PATTERN = "(?i)(广告|推广)"
let INTRO_LABEL_PATTERN = "(?i)(片头|片头动画|开场动画|开场白|前情提要|intro|opening|\\bop\\b)"
let OUTRO_LABEL_PATTERN = "(?i)(片尾|片尾动画|结束画面|鸣谢|致谢|尾声|outro|ending|\\bed\\b)"
let INTERACTION_LABEL_PATTERN = "(一键三连|求三连|求关注|求点赞|互动提醒|三连提示)"
let PREVIEW_LABEL_PATTERN = "(下期预告|本集预告|前情回顾|内容回顾|精彩回顾)"
let SPONSOR_COMMENT_JUMP_KEYWORD_PATTERN = "(空降|指路|正片|跳过|恰饭|广告|商单|片头|片尾|回来)"

func parseSponsorTimestampSecondsSpec(first: String, second: String, third: String?) -> Float? {
    guard let a = Int(first), let b = Int(second) else { return nil }
    if let third = third, !third.isEmpty {
        guard let c = Int(third), (0...59).contains(b), (0...59).contains(c) else { return nil }
        return Float(a * 3600 + b * 60 + c)
    }
    guard (0...59).contains(b) else { return nil }
    return Float(a * 60 + b)
}

func classifySponsorLabelSpec(_ text: String) -> String? {
    func matches(_ pattern: String) -> Bool { text.range(of: pattern, options: .regularExpression) != nil }
    if matches(SPONSOR_LABEL_PATTERN) { return "SPONSOR" }
    if matches(INTRO_LABEL_PATTERN) { return "INTRO" }
    if matches(OUTRO_LABEL_PATTERN) { return "OUTRO" }
    if matches(INTERACTION_LABEL_PATTERN) { return "INTERACTION" }
    if matches(PREVIEW_LABEL_PATTERN) { return "PREVIEW" }
    if matches(SHORT_SPONSOR_LABEL_PATTERN) { return "SPONSOR" }
    return nil
}

struct SponsorCommentJumpHintSpec: Equatable { var targetSec: Float; var likes: Int; var isTop: Bool; var categoryHint: String? }
struct SponsorCommentSegmentSpec: Equatable { var startSec: Float; var endSec: Float; var category: String; var actionType: String; var votes: Int; var confidence: Float; var noteKey: String }

func resolveSponsorCommentJumpTargetSpec(text: String, videoDurationSeconds: Float) -> Float? {
    if text.range(of: SPONSOR_COMMENT_JUMP_KEYWORD_PATTERN, options: .regularExpression) == nil { return nil }
    guard let regex = try? NSRegularExpression(pattern: SPONSOR_TIMESTAMP_TOKEN_PATTERN) else { return nil }
    let ns = text as NSString
    let matches = regex.matches(in: text, options: [], range: NSRange(location: 0, length: ns.length))
    if matches.count != 1 { return nil }
    let m = matches[0]
    let thirdRange = m.range(at: 3)
    let third = thirdRange.location == NSNotFound ? nil : ns.substring(with: thirdRange)
    guard let target = parseSponsorTimestampSecondsSpec(first: ns.substring(with: m.range(at: 1)), second: ns.substring(with: m.range(at: 2)), third: third) else { return nil }
    if target < 5 { return nil }
    if videoDurationSeconds > 0 && target >= videoDurationSeconds - 2 { return nil }
    return target
}

func clusterSponsorJumpHintsSpec(_ hints: [SponsorCommentJumpHintSpec], videoDurationSeconds: Float) -> [SponsorCommentSegmentSpec] {
    let sorted = hints.sorted { $0.targetSec < $1.targetSec }
    var clusters: [[SponsorCommentJumpHintSpec]] = []
    for hint in sorted {
        if let index = clusters.firstIndex(where: { abs(($0.first?.targetSec ?? 0) - hint.targetSec) <= 4 }) {
            clusters[index].append(hint)
        } else {
            clusters.append([hint])
        }
    }
    var segments: [SponsorCommentSegmentSpec] = []
    for cluster in clusters {
        let best = cluster.max { a, b in (a.isTop ? 10_000 : 0) + a.likes < (b.isTop ? 10_000 : 0) + b.likes }!
        let targetSec = cluster.reduce(Float(0)) { $0 + $1.targetSec } / Float(cluster.count)
        let hasConsensus = cluster.count >= 2 || best.isTop || best.likes >= 50
        let earlyIntroWindow = targetSec <= 150 && (videoDurationSeconds <= 0 || targetSec <= videoDurationSeconds * 0.35)
        let votes = max(1, cluster.reduce(0) { $0 + max(1, $1.likes) })
        if earlyIntroWindow && (best.categoryHint == "INTRO" || best.categoryHint == nil) {
            segments.append(SponsorCommentSegmentSpec(startSec: 0, endSec: targetSec, category: best.categoryHint ?? "INTRO", actionType: "SKIP", votes: votes, confidence: hasConsensus ? 0.85 : 0.72, noteKey: "comment_intro"))
        } else {
            segments.append(SponsorCommentSegmentSpec(startSec: targetSec, endSec: targetSec + 1, category: "POI_HIGHLIGHT", actionType: "POI", votes: votes, confidence: hasConsensus ? 0.85 : 0.70, noteKey: "comment_poi"))
        }
    }
    return segments
}