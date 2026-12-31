import Foundation

/// 上游 QuickContentFilterPolicy.kt 的 Swift 对照：快捷内容过滤目标/动态类型快捷项与候选关键词提取。
enum QuickDynamicTypeShortcut: String, CaseIterable, Equatable {
    case forward, lottery, goods, reserve, article, liveRcmd
    var label: String {
        switch self {
        case .forward: return "以后自动隐藏所有转发动态"
        case .lottery: return "以后自动隐藏所有抽奖动态"
        case .goods: return "以后自动隐藏所有带货动态"
        case .reserve: return "以后自动隐藏所有预约动态"
        case .article: return "以后自动隐藏所有专栏动态"
        case .liveRcmd: return "以后自动隐藏所有直播推荐动态"
        }
    }
}

enum QuickContentFilterScope: Equatable {
    case video, dynamic
}

struct QuickFilterVideo: Equatable {
    var title: String = ""
    var tname: String = ""
    var ownerMid: Int64 = 0
    var ownerName: String = ""
    var ownerFace: String = ""
}

struct QuickFilterDynamic: Equatable {
    var type: String = ""
    var text: String = ""
    var authorMid: Int64 = 0
    var authorName: String = ""
    var authorFace: String = ""
}

struct QuickContentFilterTarget: Equatable {
    let sourceLabel: String
    let previewText: String
    let defaultScope: QuickContentFilterScope
    let candidateKeywords: [String]
    let authorMid: Int64
    let authorName: String
    let authorFace: String
    let dynamicTypeShortcuts: [QuickDynamicTypeShortcut]

    static func fromVideo(_ video: QuickFilterVideo) -> QuickContentFilterTarget {
        let extras = video.tname.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? [] : [video.tname]
        return QuickContentFilterTarget(sourceLabel: "已隐藏该视频", previewText: video.title, defaultScope: .video, candidateKeywords: QuickContentFilterPolicy.extractQuickFilterCandidates(rawText: video.title, extraLabels: extras), authorMid: video.ownerMid, authorName: video.ownerName, authorFace: video.ownerFace, dynamicTypeShortcuts: [])
    }

    static func fromDynamic(_ item: QuickFilterDynamic) -> QuickContentFilterTarget {
        var shortcuts: [QuickDynamicTypeShortcut] = []
        let type = item.type.uppercased()
        if type == "DYNAMIC_TYPE_FORWARD" { shortcuts.append(.forward) }
        if type == "DYNAMIC_TYPE_ARTICLE" { shortcuts.append(.article) }
        if type == "DYNAMIC_TYPE_LIVE_RCMD" { shortcuts.append(.liveRcmd) }
        if item.text.contains("互动抽奖") { shortcuts.append(.lottery) }
        let firstLine = item.text.split(whereSeparator: { $0.isNewline }).map(String.init).first(where: { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }) ?? ""
        let preview = firstLine.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? (item.authorName.isEmpty ? "该动态" : item.authorName + " 的动态") : firstLine
        return QuickContentFilterTarget(sourceLabel: "已隐藏该动态", previewText: preview, defaultScope: .dynamic, candidateKeywords: QuickContentFilterPolicy.extractQuickFilterCandidates(rawText: item.text), authorMid: item.authorMid, authorName: item.authorName, authorFace: item.authorFace, dynamicTypeShortcuts: shortcuts)
    }
}

enum QuickContentFilterPolicy {
    private static let bracketTagPattern = "[#【《「\\[]([^#】》」\\]\\n]{2,16})[#】》」\\]]"
    private static let urlCleanupPattern = "(?i)https?://\\S+"
    private static let splitTokenPattern = "[\\s,，。！？!?、/|｜·:：;；()（）\\[\\]【】《》「」\"'“”~～\\-—]+"

    static func extractQuickFilterCandidates(rawText: String, extraLabels: [String] = [], limit: Int = 8) -> [String] {
        if rawText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && extraLabels.isEmpty { return [] }
        var seen = Set<String>()
        var result: [String] = []
        func tryAdd(_ candidate: String) {
            let word = candidate.trimmingCharacters(in: .whitespacesAndNewlines)
            if word.count < 2 || word.count > 14 { return }
            if word.allSatisfy({ $0.isNumber }) { return }
            if seen.insert(word.lowercased()).inserted && result.count < limit { result.append(word) }
        }
        var cleaned = rawText
        if let urlRegex = try? NSRegularExpression(pattern: urlCleanupPattern) {
            let range = NSRange(location: 0, length: (cleaned as NSString).length)
            cleaned = urlRegex.stringByReplacingMatches(in: cleaned, range: range, withTemplate: " ")
        }
        if let bracketRegex = try? NSRegularExpression(pattern: bracketTagPattern) {
            let ns = cleaned as NSString
            for match in bracketRegex.matches(in: cleaned, range: NSRange(location: 0, length: ns.length)) where match.numberOfRanges > 1 {
                tryAdd(ns.substring(with: match.range(at: 1)))
            }
        }
        for label in extraLabels { tryAdd(label) }
        if let splitRegex = try? NSRegularExpression(pattern: splitTokenPattern) {
            let ns = cleaned as NSString
            let range = NSRange(location: 0, length: ns.length)
            var last = 0
            for match in splitRegex.matches(in: cleaned, range: range) {
                if match.range.location > last {
                    let segment = ns.substring(with: NSRange(location: last, length: match.range.location - last))
                    if segment.count >= 2 && segment.count <= 12 { tryAdd(segment) }
                }
                last = match.range.location + match.range.length
            }
            if last < ns.length {
                let segment = ns.substring(with: NSRange(location: last, length: ns.length - last))
                if segment.count >= 2 && segment.count <= 12 { tryAdd(segment) }
            }
        } else { tryAdd(cleaned) }
        return result
    }
}