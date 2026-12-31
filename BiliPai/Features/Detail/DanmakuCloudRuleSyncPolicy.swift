import Foundation

/// 上游 DanmakuCloudRuleSyncPolicy.kt 的 Swift 对照：云端弹幕屏蔽规则类型/CRC32/本地规则互转与新增/删除计算。
struct DanmakuBlockRuleSections: Equatable {
    var keywordRules: [String] = []
    var regexRules: [String] = []
    var userHashRules: [String] = []
}

struct DanmakuCloudFilterRule: Equatable {
    var id: Int64
    var type: Int
    var filter: String
}

struct CloudRuleAdd: Equatable {
    let type: Int
    let filter: String
}

enum DanmakuCloudRuleSyncPolicy {
    static let CLOUD_TYPE_KEYWORD = 0
    static let CLOUD_TYPE_REGEX = 1
    static let CLOUD_TYPE_UID = 2

    static func crc32Hex(_ input: String) -> String {
        var crc: UInt32 = 0xFFFFFFFF
        for byte in input.utf8 {
            crc ^= UInt32(byte)
            for _ in 0..<8 {
                if crc & 1 != 0 { crc = (crc >> 1) ^ 0xEDB88320 } else { crc >>= 1 }
            }
        }
        let value = crc ^ 0xFFFFFFFF
        return String(value, radix: 16)
    }

    private static func isDanmakuRegexRule(_ body: String) -> Bool {
        let lower = body.lowercased()
        if lower.hasPrefix("regex:") || lower.hasPrefix("re:") { return true }
        return body.hasPrefix("/") && body.hasSuffix("/") && body.count >= 2
    }

    private static func isDanmakuRegexRuleCandidate(_ body: String) -> Bool {
        body.contains("\\") || body.contains(".*") || body.contains("[") || body.contains("(")
    }

    static func cloudRuleToLocalRule(type: Int, filter: String) -> String? {
        let body = filter.trimmingCharacters(in: .whitespacesAndNewlines)
        if body.isEmpty { return nil }
        switch type {
        case CLOUD_TYPE_KEYWORD: return body
        case CLOUD_TYPE_REGEX: return (isDanmakuRegexRule(body) || isDanmakuRegexRuleCandidate(body)) ? body : "regex:" + body
        case CLOUD_TYPE_UID: return body.allSatisfy({ $0.isNumber }) ? "hash:" + body : "uid:" + body
        default: return nil
        }
    }

    private static func stripRulePrefix(_ rule: String, prefixes: [String]) -> String? {
        let trimmed = rule.trimmingCharacters(in: .whitespacesAndNewlines)
        var body = trimmed
        for prefix in prefixes {
            if trimmed.lowercased().hasPrefix(prefix.lowercased()) { body = String(trimmed.dropFirst(prefix.count)); break }
        }
        let trimmedBody = body.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmedBody.isEmpty ? nil : trimmedBody
    }

    static func localRegexRuleToCloudFilter(_ rule: String) -> String? {
        guard var body = stripRulePrefix(rule, prefixes: ["regex:", "re:"]) else { return nil }
        if body.hasPrefix("/") && body.hasSuffix("/") && body.count >= 2 { body = String(body.dropFirst().dropLast()) }
        let trimmed = body.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }

    static func localUidRuleToCloudFilter(_ rule: String) -> String? {
        guard let body = stripRulePrefix(rule, prefixes: ["uid:", "user:", "hash:"]) else { return nil }
        let isHashPrefix = rule.trimmingCharacters(in: .whitespacesAndNewlines).lowercased().hasPrefix("hash:")
        if !isHashPrefix && body.allSatisfy({ $0.isNumber }) { return crc32Hex(body) }
        return body
    }

    static func resolveCloudRuleAdds(baseline: DanmakuBlockRuleSections, current: DanmakuBlockRuleSections) -> [CloudRuleAdd] {
        var adds: [CloudRuleAdd] = []
        let baselineKeywords = Set(baseline.keywordRules)
        for rule in current.keywordRules where !baselineKeywords.contains(rule) {
            let filter = rule.trimmingCharacters(in: .whitespacesAndNewlines)
            if !filter.isEmpty { adds.append(CloudRuleAdd(type: CLOUD_TYPE_KEYWORD, filter: filter)) }
        }
        let baselineRegex = Set(baseline.regexRules)
        for rule in current.regexRules where !baselineRegex.contains(rule) {
            if let filter = localRegexRuleToCloudFilter(rule) { adds.append(CloudRuleAdd(type: CLOUD_TYPE_REGEX, filter: filter)) }
        }
        let baselineUid = Set(baseline.userHashRules)
        for rule in current.userHashRules where !baselineUid.contains(rule) {
            if let filter = localUidRuleToCloudFilter(rule) { adds.append(CloudRuleAdd(type: CLOUD_TYPE_UID, filter: filter)) }
        }
        return adds
    }

    static func resolveCloudRuleDeletes(cloudRules: [DanmakuCloudFilterRule], current: DanmakuBlockRuleSections) -> [Int64] {
        let keywordSet = Set(current.keywordRules)
        let regexSet = Set(current.regexRules)
        let uidSet = Set(current.userHashRules)
        return cloudRules.compactMap { cloud in
            let local = cloudRuleToLocalRule(type: cloud.type, filter: cloud.filter)
            let stillPresent: Bool
            switch cloud.type {
            case CLOUD_TYPE_KEYWORD: stillPresent = local != nil && keywordSet.contains(local!)
            case CLOUD_TYPE_REGEX: stillPresent = local != nil && regexSet.contains(local!)
            case CLOUD_TYPE_UID: stillPresent = local != nil && uidSet.contains(local!)
            default: stillPresent = true
            }
            return stillPresent ? nil : cloud.id
        }
    }
}