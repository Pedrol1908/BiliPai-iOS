import Foundation

/// 上游 LiveShieldRules.kt 的 Swift 对照：直播屏蔽规则等级/排名/认证值更新与云端回读合并。
struct LiveShieldInfo: Equatable {
    var level: Int = 0
    var rank: Int = 0
    var verify: Int = 0
}

enum LiveShieldRule: String, CaseIterable {
    case level, rank, verify

    func valueIn(_ info: LiveShieldInfo) -> Int {
        switch self { case .level: return info.level; case .rank: return info.rank; case .verify: return info.verify }
    }

    func update(_ info: LiveShieldInfo, value: Int) -> LiveShieldInfo {
        var copy = info
        switch self { case .level: copy.level = value; case .rank: copy.rank = value; case .verify: copy.verify = value }
        return copy
    }
}

struct LiveShieldRuleUpdate {
    let saved: [LiveShieldRule: Int]
    let firstFailure: Error?
    let refreshed: LiveShieldInfo?
    var confirmed: Bool { !saved.isEmpty }
    func mergeWith(previous: LiveShieldInfo?) -> LiveShieldInfo {
        var info = refreshed ?? previous ?? LiveShieldInfo()
        for (rule, value) in saved { info = rule.update(info, value: value) }
        return info
    }
}

enum LiveShieldRules {
    static func saveLiveShieldRules(changes: [LiveShieldRule: Int], write: (LiveShieldRule, Int) async -> Result<Void, Error>, read: () async -> Result<LiveShieldInfo, Error>) async -> LiveShieldRuleUpdate {
        var saved: [LiveShieldRule: Int] = [:]
        var firstFailure: Error?
        for (rule, value) in changes {
            switch await write(rule, value) {
            case .success: saved[rule] = value
            case .failure(let error): if firstFailure == nil { firstFailure = error }
            }
        }
        var refreshed: LiveShieldInfo?
        if saved.keys.contains(where: { $0 != .level }) {
            if case .success(let info) = await read() { refreshed = info }
        }
        return LiveShieldRuleUpdate(saved: saved, firstFailure: firstFailure, refreshed: refreshed)
    }
}