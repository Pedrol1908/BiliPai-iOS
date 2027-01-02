import Foundation

/// 上游 video/danmaku/CommunityDanmakuPackPolicy.kt 的 Swift 对照：社区弹幕词包 ID 提取、JSON 解析（分页/详情/标签）与嵌套量词回溯风险拦截。
let COMMUNITY_DANMAKU_PACK_BASE_URL = "https://harrynull.tech/bilibili"
let MAX_COMMUNITY_PACK_RULES = 500
let MAX_COMMUNITY_REGEX_LENGTH = 240
private let communityPackIdPattern = try! NSRegularExpression(pattern: "^[A-Za-z0-9_-]{8,64}$")

enum CommunityDanmakuSort: String, CaseIterable, Equatable {
    case usage = "usage", time = "time"
}

struct CommunityDanmakuFilterEntry: Equatable {
    var type: Int
    var filter: String
}

struct CommunityDanmakuPack: Equatable {
    var id: String
    var name: String
    var description: String = ""
    var authorUid: String = ""
    var tags: [String] = []
    var usageCount: Int = 0
    var safeLevel: Int? = nil
    var timeMillis: Int64? = nil
    var filters: [CommunityDanmakuFilterEntry] = []

    var keywordCount: Int { filters.filter { $0.type == 0 }.count }
    var regexCount: Int { filters.filter { $0.type == 1 }.count }
    var userHashCount: Int { filters.filter { $0.type == 2 }.count }
}

struct CommunityDanmakuPackPage: Equatable {
    var items: [CommunityDanmakuPack] = []
    var currentPage: Int = 1
    var lastPage: Int = 1
    var total: Int = 0

    var hasMore: Bool { currentPage < lastPage }
}

func buildCommunityDanmakuPackWebUrl(packId: String) -> String {
    COMMUNITY_DANMAKU_PACK_BASE_URL + "/#/list/" + packId
}

private func decodeCommunityPackComponent(_ raw: String) -> String {
    raw.removingPercentEncoding ?? raw
}

private func isValidCommunityPackId(_ raw: String) -> Bool {
    let ns = raw as NSString
    let range = NSRange(location: 0, length: ns.length)
    return communityPackIdPattern.firstMatch(in: raw, options: [], range: range) != nil
}

/// 从分享链接、导出链接或纯 ID 提取词包 ID；仅信任 harrynull.tech 域名（无 scheme 的纯 ID 也接受）。
func extractCommunityDanmakuPackId(_ input: String) -> String? {
    let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.isEmpty { return nil }
    if isValidCommunityPackId(trimmed) { return trimmed }
    if let schemeRange = trimmed.range(of: "://") {
        let rest = trimmed[schemeRange.upperBound...]
        var host = String(rest)
        for sep in ["/", "?", "#", ":"] { if let idx = host.firstIndex(of: Character(sep)) { host = String(host[..<idx]) } }
        host = host.lowercased()
        if host != "harrynull.tech" && !host.hasSuffix(".harrynull.tech") { return nil }
    }
    for marker in ["#/list/", "/list/"] {
        if let range = trimmed.range(of: marker) {
            var tail = String(trimmed[range.upperBound...])
            for sep in ["?", "#", "/"] { if let idx = tail.firstIndex(of: Character(sep)) { tail = String(tail[..<idx]) } }
            let decoded = decodeCommunityPackComponent(tail).trimmingCharacters(in: .whitespacesAndNewlines)
            if isValidCommunityPackId(decoded) { return decoded }
        }
    }
    if let q = trimmed.firstIndex(of: "?") {
        var query = String(trimmed[trimmed.index(after: q)...])
        if let hash = query.firstIndex(of: "#") { query = String(query[..<hash]) }
        for pair in query.split(separator: "&") {
            let parts = pair.split(separator: "=", maxSplits: 1, omittingEmptySubsequences: false)
            if parts.count == 2 && parts[0] == "id" {
                let decoded = decodeCommunityPackComponent(String(parts[1])).trimmingCharacters(in: .whitespacesAndNewlines)
                if isValidCommunityPackId(decoded) { return decoded }
            }
        }
    }
    return nil
}

private func jsonDictionary(_ raw: String) -> [String: Any]? {
    guard let data = raw.data(using: .utf8) else { return nil }
    return (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
}

func parseCommunityDanmakuTagsJson(_ raw: String) -> [String] {
    guard let data = raw.data(using: .utf8), let array = (try? JSONSerialization.jsonObject(with: data)) as? [Any] else { return [] }
    var seen = Set<String>()
    var result: [String] = []
    for element in array {
        guard let text = (element as? String)?.trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty else { continue }
        if seen.insert(text).inserted { result.append(text) }
    }
    return result
}

private func parseCommunityDanmakuPackObject(_ obj: [String: Any]) -> CommunityDanmakuPack? {
    guard let id = (obj["_id"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines), !id.isEmpty else { return nil }
    let rawName = (obj["name"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let name = rawName.isEmpty ? id : rawName
    let description = (obj["description"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    var authorUid = (obj["username"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    if authorUid.isEmpty { authorUid = (obj["uid"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? (obj["uid"].map { "\($0)" } ?? "") }
    let tags = (obj["tags"] as? [Any])?.compactMap { ($0 as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty } ?? []
    let uniqueTags = Array(NSOrderedSet(array: tags)) as? [String] ?? tags
    let usage = (obj["usage"] as? NSNumber)?.intValue ?? 0
    let safeLevel = (obj["safe-level"] as? NSNumber)?.intValue
    let timeMillis = (obj["time"] as? NSNumber)?.int64Value
    var filters: [CommunityDanmakuFilterEntry] = []
    if let rawFilters = obj["filters"] as? [Any] {
        for entry in rawFilters {
            guard let dict = entry as? [String: Any], let type = (dict["type"] as? NSNumber)?.intValue, (0...2).contains(type) else { continue }
            let filter = (dict["filter"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            if !filter.isEmpty { filters.append(CommunityDanmakuFilterEntry(type: type, filter: filter)) }
        }
    }
    return CommunityDanmakuPack(id: id, name: name, description: description, authorUid: authorUid, tags: uniqueTags, usageCount: usage, safeLevel: safeLevel, timeMillis: timeMillis, filters: filters)
}

func parseCommunityDanmakuPackPageJson(_ raw: String) -> CommunityDanmakuPackPage {
    guard let root = jsonDictionary(raw) else { return CommunityDanmakuPackPage() }
    var items: [CommunityDanmakuPack] = []
    if let rawItems = root["data"] as? [Any] {
        for element in rawItems {
            if let obj = element as? [String: Any], let pack = parseCommunityDanmakuPackObject(obj), !pack.filters.isEmpty { items.append(pack) }
        }
    }
    let currentPage = (root["current_page"] as? NSNumber)?.intValue ?? 1
    let lastPage = (root["last_page"] as? NSNumber)?.intValue ?? 1
    let total = (root["total"] as? NSNumber)?.intValue ?? items.count
    return CommunityDanmakuPackPage(items: items, currentPage: currentPage, lastPage: lastPage, total: total)
}

func parseCommunityDanmakuPackJson(_ raw: String) -> CommunityDanmakuPack? {
    guard let root = jsonDictionary(raw) else { return nil }
    let packObj = (root["data"] as? [String: Any]) ?? root
    return parseCommunityDanmakuPackObject(packObj)
}

private func isUnboundedBraceQuantifier(_ pattern: [Character], _ index: Int) -> Bool {
    guard index < pattern.count, pattern[index] == "{" else { return false }
    var cursor = index + 1
    var digits = ""
    while cursor < pattern.count, pattern[cursor].isNumber { digits.append(pattern[cursor]); cursor += 1 }
    if cursor >= pattern.count { return false }
    if pattern[cursor] == "," {
        cursor += 1
        var upperDigits = ""
        while cursor < pattern.count, pattern[cursor].isNumber { upperDigits.append(pattern[cursor]); cursor += 1 }
        return cursor < pattern.count && pattern[cursor] == "}" && upperDigits.isEmpty
    }
    return false
}

/// 粗粒度拦截明显具备指数级回溯风险的嵌套量词正则（如 (.*)*、(a+)+），保护高频弹幕匹配线程。
func hasNestedQuantifierRisk(_ pattern: String) -> Bool {
    let chars = Array(pattern)
    var escaped = false
    var inCharClass = false
    var groupHasUnbounded: [Bool] = []
    var index = 0
    while index < chars.count {
        let ch = chars[index]
        if escaped { escaped = false; index += 1; continue }
        if ch == "\\" { escaped = true; index += 1; continue }
        if inCharClass { if ch == "]" { inCharClass = false }; index += 1; continue }
        switch ch {
        case "[": inCharClass = true
        case "(": groupHasUnbounded.append(false)
        case ")":
            let inner = groupHasUnbounded.popLast() ?? false
            let next = index + 1
            let hasOuter = next < chars.count && (chars[next] == "*" || chars[next] == "+" || chars[next] == "?" || chars[next] == "{")
            if inner && hasOuter { return true }
            let isUnboundedOuter = next < chars.count && (chars[next] == "*" || chars[next] == "+" || isUnboundedBraceQuantifier(chars, next))
            if let last = groupHasUnbounded.indices.last, inner || (hasOuter && isUnboundedOuter) { groupHasUnbounded[last] = true }
        case "*", "+":
            if let last = groupHasUnbounded.indices.last { groupHasUnbounded[last] = true }
        case "{":
            if let last = groupHasUnbounded.indices.last, isUnboundedBraceQuantifier(chars, index) { groupHasUnbounded[last] = true }
        default: break
        }
        index += 1
    }
    return false
}

func isSafeCommunityDanmakuRegex(_ pattern: String) -> Bool {
    let trimmed = pattern.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.isEmpty || trimmed.count > MAX_COMMUNITY_REGEX_LENGTH { return false }
    return !hasNestedQuantifierRisk(trimmed) && (try? NSRegularExpression(pattern: trimmed, options: [])) != nil
}