import Foundation

/// 上游 InboxUserInfoResolver.kt 的 Swift 对照：私信会话用户信息展示/拉取判定/缺失 mid 选择与合并。
struct UserBasicInfo: Equatable {
    var mid: Int64
    var name: String
    var face: String
    var hasSpaceProfile: Bool? = nil
}

struct InboxAccountInfo: Equatable {
    var name: String = ""
    var avatarUrl: String = ""
}

struct InboxSessionUserItem: Equatable {
    var session_type: Int = 0
    var talker_id: Int64 = 0
    var account_info: InboxAccountInfo? = nil
}

enum InboxUserInfoResolver {
    static func canOpenChatPeerSpace(sessionType: Int, talkerId: Int64, hasSpaceProfile: Bool?) -> Bool {
        sessionType == 1 && talkerId > 0 && hasSpaceProfile != false
    }

    private static func cleanValue(_ value: String?) -> String {
        value?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    }

    private static func normalizeAvatarUrl(_ raw: String?) -> String {
        let value = cleanValue(raw)
        if value.isEmpty { return "" }
        if value.hasPrefix("//") { return "https:" + value }
        if value.hasPrefix("http://") { return "https://" + value.dropFirst("http://".count) }
        return value
    }

    static func sessionUserInfo(session: InboxSessionUserItem, profileMid: Int64? = nil) -> UserBasicInfo? {
        if session.session_type != 1 || session.talker_id <= 0 { return nil }
        let spaceAvailability: Bool?
        if let profileMid = profileMid { spaceAvailability = profileMid <= 0 ? false : nil } else { spaceAvailability = nil }
        return mergeFetchedUserInfo(existing: nil, fetched: UserBasicInfo(mid: session.talker_id, name: session.account_info?.name ?? "", face: session.account_info?.avatarUrl ?? "", hasSpaceProfile: spaceAvailability))
    }

    static func resolveDisplayName(cached: UserBasicInfo?, session: InboxSessionUserItem) -> String {
        let cachedName = cleanValue(cached?.name)
        if !cachedName.isEmpty { return cachedName }
        let sessionName = cleanValue(session.account_info?.name)
        if !sessionName.isEmpty { return sessionName }
        return "用户" + String(session.talker_id)
    }

    static func resolveDisplayAvatar(cached: UserBasicInfo?, session: InboxSessionUserItem) -> String {
        let cachedAvatar = normalizeAvatarUrl(cached?.face)
        if !cachedAvatar.isEmpty { return cachedAvatar }
        return normalizeAvatarUrl(session.account_info?.avatarUrl)
    }

    static func hasCompleteUserInfo(_ info: UserBasicInfo?) -> Bool {
        guard let info = info else { return false }
        return !cleanValue(info.name).isEmpty && !normalizeAvatarUrl(info.face).isEmpty
    }

    static func shouldFetchUserInfo(mid: Int64, cache: [Int64: UserBasicInfo]) -> Bool {
        guard let cached = cache[mid] else { return true }
        return !hasCompleteUserInfo(cached)
    }

    static func selectMissingUserInfoMids(mids: [Int64], cache: [Int64: UserBasicInfo]) -> [Int64] {
        var seen = Set<Int64>()
        return mids.filter { seen.insert($0).inserted }.filter { shouldFetchUserInfo(mid: $0, cache: cache) }
    }

    private static func hasCompleteSessionAccountInfo(_ session: InboxSessionUserItem) -> Bool {
        guard let account = session.account_info else { return false }
        return !cleanValue(account.name).isEmpty && !normalizeAvatarUrl(account.avatarUrl).isEmpty
    }

    static func shouldFetchSessionUserInfo(session: InboxSessionUserItem, cache: [Int64: UserBasicInfo]) -> Bool {
        if session.session_type != 1 || session.talker_id <= 0 { return false }
        if hasCompleteSessionAccountInfo(session) { return false }
        return shouldFetchUserInfo(mid: session.talker_id, cache: cache)
    }

    static func mergeFetchedUserInfo(existing: UserBasicInfo?, fetched: UserBasicInfo?) -> UserBasicInfo? {
        guard let fetched = fetched else { return existing }
        let mergedMid = fetched.mid > 0 ? fetched.mid : (existing?.mid ?? 0)
        if mergedMid <= 0 { return existing }
        let mergedName = cleanValue(fetched.name).isEmpty ? cleanValue(existing?.name) : cleanValue(fetched.name)
        let fetchedFace = normalizeAvatarUrl(fetched.face)
        let mergedFace = fetchedFace.isEmpty ? normalizeAvatarUrl(existing?.face) : fetchedFace
        let mergedHasSpaceProfile = fetched.hasSpaceProfile ?? existing?.hasSpaceProfile
        if mergedName.isEmpty && mergedFace.isEmpty && mergedHasSpaceProfile == nil { return existing }
        return UserBasicInfo(mid: mergedMid, name: mergedName, face: mergedFace, hasSpaceProfile: mergedHasSpaceProfile)
    }
}