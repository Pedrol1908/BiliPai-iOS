import Foundation

/// 上游 video/danmaku/DanmakuKeywordFilterPolicy.kt 的 Swift 对照：弹幕屏蔽规则拆分（保留正则内逗号）、JSON/XML 导入、分区与关键词/正则/用户哈希匹配。
private let DANMAKU_REGEX_RULE_PREFIX = "regex:"
private let DANMAKU_SHORT_REGEX_RULE_PREFIX = "re:"
private let DANMAKU_USER_HASH_RULE_PREFIX = "uid:"
private let DANMAKU_USER_RULE_PREFIX = "user:"
private let DANMAKU_HASH_RULE_PREFIX = "hash:"

enum DanmakuBlockRuleGroup: String, Equatable {
    case keyword = "KEYWORD"
    case regex = "REGEX"
    case userHash = "USER_HASH"
}

struct DanmakuBlockRuleImportResult: Equatable {
    var rules: [String] = []
    var invalidEntries: [String] = []
    var skippedDisabledCount: Int = 0
    var errorMessage: String? = nil

    var sections: DanmakuBlockRuleSections { partitionDanmakuBlockRules(rules) }
    var canImport: Bool { errorMessage == nil && !rules.isEmpty }
}

enum DanmakuCompiledRuleMatcher: Equatable {
    case keyword(String)
    case regex(pattern: String)
    case userHash(String)

    func matches(content: String, userHash: String = "") -> Bool {
        switch self {
        case .keyword(let keyword):
            return keyword.isEmpty ? false : content.range(of: keyword, options: .caseInsensitive) != nil
        case .regex(let pattern):
            guard let regex = try? NSRegularExpression(pattern: pattern, options: []) else { return false }
            let range = NSRange(content.startIndex..<content.endIndex, in: content)
            return regex.firstMatch(in: content, options: [], range: range) != nil
        case .userHash(let rule):
            if userHash.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return false }
            return userHash.caseInsensitiveCompare(rule) == .orderedSame
        }
    }
}

private func isDanmakuRegexPrefixRule(_ line: String) -> Bool {
    let lower = line.lowercased()
    return lower.hasPrefix(DANMAKU_REGEX_RULE_PREFIX) || lower.hasPrefix(DANMAKU_SHORT_REGEX_RULE_PREFIX) || (line.hasPrefix("/") && line.hasSuffix("/") && line.count >= 2)
}

private func isDanmakuUserRuleCandidate(_ line: String) -> Bool {
    let lower = line.lowercased()
    return lower.hasPrefix(DANMAKU_USER_HASH_RULE_PREFIX) || lower.hasPrefix(DANMAKU_USER_RULE_PREFIX) || lower.hasPrefix(DANMAKU_HASH_RULE_PREFIX)
}

private func isDanmakuRegexRuleCandidate(_ line: String) -> Bool {
    return line.contains("\\") || line.contains(".*") || line.contains("[") || line.contains("(")
}

/// 按逗号拆分规则，同时尊重花括号/方括号/圆括号与转义，以及 /.../ 正则中的逗号。
func splitLineByCommasRespectingRegex(_ line: String) -> [String] {
    var tokens: [String] = []
    var current = ""
    var braceDepth = 0, bracketDepth = 0, parenDepth = 0
    var inSlashRegex = false
    var isEscaped = false
    for ch in line {
        if isEscaped { current.append(ch); isEscaped = false; continue }
        switch ch {
        case "\\": isEscaped = true; current.append(ch)
        case "{": braceDepth += 1; current.append(ch)
        case "}": if braceDepth > 0 { braceDepth -= 1 }; current.append(ch)
        case "[": bracketDepth += 1; current.append(ch)
        case "]": if bracketDepth > 0 { bracketDepth -= 1 }; current.append(ch)
        case "(": parenDepth += 1; current.append(ch)
        case ")": if parenDepth > 0 { parenDepth -= 1 }; current.append(ch)
        case "/":
            let tokenSoFar = current.trimmingCharacters(in: .whitespacesAndNewlines)
            if tokenSoFar.isEmpty { inSlashRegex = true } else if inSlashRegex { inSlashRegex = false }
            current.append(ch)
        case ",", "，":
            if braceDepth > 0 || bracketDepth > 0 || parenDepth > 0 || inSlashRegex { current.append(ch) }
            else {
                let token = current.trimmingCharacters(in: .whitespacesAndNewlines)
                if !token.isEmpty { tokens.append(token) }
                current = ""
            }
        default: current.append(ch)
        }
    }
    let last = current.trimmingCharacters(in: .whitespacesAndNewlines)
    if !last.isEmpty { tokens.append(last) }
    return tokens
}

func splitDanmakuBlockRuleLine(_ line: String) -> [String] {
    let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.isEmpty { return [] }
    if isDanmakuRegexPrefixRule(trimmed) || isDanmakuUserRuleCandidate(trimmed) { return [trimmed] }
    if !trimmed.contains(",") && !trimmed.contains("，") { return [trimmed] }
    return splitLineByCommasRespectingRegex(trimmed)
}

private func parseDanmakuBlockRulesJson(_ raw: String) -> [String]? {
    guard let data = raw.data(using: .utf8), let root = try? JSONSerialization.jsonObject(with: data) else { return nil }
    var result: [String] = []
    func appendRule(_ value: String) {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty && !result.contains(trimmed) { result.append(trimmed) }
    }
    if let array = root as? [Any] {
        for element in array {
            if let text = element as? String { appendRule(text) }
            else if let object = element as? [String: Any] {
                if let enabled = object["enabled"] as? Bool, !enabled { continue }
                if let enabledNumber = object["enabled"] as? NSNumber, enabledNumber.intValue == 0 { continue }
                if let filter = object["filter"] as? String { appendRule(filter) }
                else if let text = object["text"] as? String { appendRule(text) }
                else if let rule = object["rule"] as? String { appendRule(rule) }
            }
        }
        return result
    }
    if let object = root as? [String: Any] {
        for key in ["rules", "keywords", "items", "data"] {
            if let nested = object[key] {
                if let data = try? JSONSerialization.data(withJSONObject: nested), let text = String(data: data, encoding: .utf8), let parsed = parseDanmakuBlockRulesJson(text) { return parsed }
            }
        }
    }
    return nil
}

func parseDanmakuBlockRules(_ raw: String) -> [String] {
    if let parsed = parseDanmakuBlockRulesJson(raw) { return parsed }
    var seen = Set<String>()
    var result: [String] = []
    for line in raw.split(whereSeparator: { $0 == "\n" || $0 == "\r" }).map(String.init) {
        for token in splitDanmakuBlockRuleLine(line) {
            let trimmed = token.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty && seen.insert(trimmed).inserted { result.append(trimmed) }
        }
    }
    return result
}

private func parseDanmakuBlockRuleXmlImport(_ raw: String) -> DanmakuBlockRuleImportResult {
    // 简化 XML 导入：提取 <item>/<rule>/<keyword> 文本并按行拆分；不展开任何 DTD 或外部实体。
    var rules: [String] = []
    let pattern = "<(?:item|rule|keyword)[^>]*>(.*?)</(?:item|rule|keyword)>"
    if let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive, .dotMatchesLineSeparators]) {
        let ns = raw as NSString
        for match in regex.matches(in: raw, options: [], range: NSRange(location: 0, length: ns.length)) where match.numberOfRanges == 2 {
            let body = ns.substring(with: match.range(at: 1))
            for line in body.split(whereSeparator: { $0 == "\n" || $0 == "\r" }) {
                for token in splitDanmakuBlockRuleLine(String(line)) { rules.append(token) }
            }
        }
    }
    var seen = Set<String>()
    let unique = rules.filter { seen.insert($0).inserted }
    return DanmakuBlockRuleImportResult(rules: unique, invalidEntries: [], skippedDisabledCount: 0, errorMessage: unique.isEmpty ? "未找到可导入规则" : nil)
}

func parseDanmakuBlockRuleImport(_ raw: String) -> DanmakuBlockRuleImportResult {
    let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.isEmpty { return DanmakuBlockRuleImportResult(errorMessage: "文件内容为空") }
    if trimmed.hasPrefix("<") { return parseDanmakuBlockRuleXmlImport(trimmed) }
    if let jsonRules = parseDanmakuBlockRulesJson(trimmed) { return DanmakuBlockRuleImportResult(rules: jsonRules) }
    return DanmakuBlockRuleImportResult(rules: parseDanmakuBlockRules(trimmed))
}

/// 按前缀分区：正则规则保留在 regexRules，uid:/user:/hash: 归入 userHashRules，其余为关键词。
func partitionDanmakuBlockRules(_ rules: [String]) -> DanmakuBlockRuleSections {
    var sections = DanmakuBlockRuleSections()
    for rule in rules {
        let trimmed = rule.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { continue }
        let lower = trimmed.lowercased()
        if lower.hasPrefix(DANMAKU_REGEX_RULE_PREFIX) || lower.hasPrefix(DANMAKU_SHORT_REGEX_RULE_PREFIX) || (trimmed.hasPrefix("/") && trimmed.hasSuffix("/") && trimmed.count >= 2) {
            if !sections.regexRules.contains(trimmed) { sections.regexRules.append(trimmed) }
        } else if isDanmakuUserRuleCandidate(trimmed) {
            if !sections.userHashRules.contains(trimmed) { sections.userHashRules.append(trimmed) }
        } else {
            if !sections.keywordRules.contains(trimmed) { sections.keywordRules.append(trimmed) }
        }
    }
    return sections
}

private func stripPrefix(_ rule: String, _ prefixes: [String]) -> String? {
    let trimmed = rule.trimmingCharacters(in: .whitespacesAndNewlines)
    let lower = trimmed.lowercased()
    for prefix in prefixes where lower.hasPrefix(prefix.lowercased()) {
        let body = String(trimmed.dropFirst(prefix.count)).trimmingCharacters(in: .whitespacesAndNewlines)
        return body.isEmpty ? nil : body
    }
    return trimmed.isEmpty ? nil : trimmed
}

/// 编译规则为可执行匹配器；无效正则规则被忽略。
func compileDanmakuBlockRules(_ rules: [String]) -> [DanmakuCompiledRuleMatcher] {
    let sections = partitionDanmakuBlockRules(rules)
    var result: [DanmakuCompiledRuleMatcher] = []
    for rule in sections.keywordRules {
        let body = rule.trimmingCharacters(in: .whitespacesAndNewlines)
        if !body.isEmpty { result.append(.keyword(body)) }
    }
    for rule in sections.regexRules {
        var pattern = stripPrefix(rule, [DANMAKU_REGEX_RULE_PREFIX, DANMAKU_SHORT_REGEX_RULE_PREFIX]) ?? ""
        if rule.hasPrefix("/") && rule.hasSuffix("/") && rule.count >= 2 { pattern = String(rule.dropFirst().dropLast()) }
        if pattern.isEmpty { continue }
        if (try? NSRegularExpression(pattern: pattern, options: [])) != nil { result.append(.regex(pattern: pattern)) }
    }
    for rule in sections.userHashRules {
        if let body = stripPrefix(rule, [DANMAKU_USER_HASH_RULE_PREFIX, DANMAKU_USER_RULE_PREFIX, DANMAKU_HASH_RULE_PREFIX]) { result.append(.userHash(body)) }
    }
    return result
}

func shouldBlockDanmakuByMatchers(content: String, matchers: [DanmakuCompiledRuleMatcher], userHash: String = "") -> Bool {
    matchers.contains { $0.matches(content: content, userHash: userHash) }
}