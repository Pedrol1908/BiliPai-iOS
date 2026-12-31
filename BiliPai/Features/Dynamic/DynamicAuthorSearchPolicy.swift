import Foundation
import CoreFoundation

/// 上游 DynamicAuthorSearchPolicy.kt 的 Swift 对照：动态关注 UP 搜索预填、拼音匹配、排序与联想模型。
let DYNAMIC_SEARCH_DIAG_TAG = "DynamicSearchDiag"

struct DynamicSidebarUser: Equatable {
    var uid: Int64 = 0
    var name: String = ""
    var face: String = ""
}

struct DynamicAuthorSearchSuggestion: Equatable {
    let keyword: String
    let richText: String
    let avatarUrl: String?
    let uid: Int64?
    let kind: String
}

enum DynamicAuthorSearchPolicy {
    static func resolveDynamicAuthorSearchPrefill(rawQuery: String) -> String {
        rawQuery.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static func pinyinMatches(name: String, keyword: String) -> Bool {
        let lowerKeyword = keyword.lowercased()
        if name.lowercased().contains(lowerKeyword) { return true }
        let mutable = NSMutableString(string: name)
        CFStringTransform(mutable, nil, kCFStringTransformMandarinLatin, false)
        CFStringTransform(mutable, nil, kCFStringTransformStripDiacritics, false)
        let latin = (mutable as String).lowercased()
        let full = latin.replacingOccurrences(of: " ", with: "")
        let initials = latin.split(separator: " ").compactMap { $0.first }.map(String.init).joined()
        return full.contains(lowerKeyword) || initials.contains(lowerKeyword)
    }

    static func searchDynamicAuthors(users: [DynamicSidebarUser], query: String) -> [DynamicSidebarUser] {
        let keyword = query.trimmingCharacters(in: .whitespacesAndNewlines)
        var seen = Set<Int64>()
        var filtered: [DynamicSidebarUser] = []
        for user in users {
            if user.uid <= 0 || user.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { continue }
            if !seen.insert(user.uid).inserted { continue }
            if keyword.isEmpty || pinyinMatches(name: user.name, keyword: keyword) { filtered.append(user) }
        }
        return filtered.sorted { lhs, rhs in
            func score(_ name: String) -> Int {
                if keyword.isEmpty { return 0 }
                if name.caseInsensitiveCompare(keyword) == .orderedSame { return 0 }
                if name.lowercased().hasPrefix(keyword.lowercased()) { return 1 }
                return 2
            }
            return score(lhs.name) < score(rhs.name)
        }
    }

    static func toSearchSuggestionUiModel(user: DynamicSidebarUser) -> DynamicAuthorSearchSuggestion {
        let face = user.face.trimmingCharacters(in: .whitespacesAndNewlines)
        return DynamicAuthorSearchSuggestion(keyword: user.name, richText: user.name, avatarUrl: face.isEmpty ? nil : user.face, uid: user.uid > 0 ? user.uid : nil, kind: "FOLLOWED_UP")
    }
}