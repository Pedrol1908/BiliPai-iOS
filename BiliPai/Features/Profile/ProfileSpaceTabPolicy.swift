import Foundation

/// 上游 profile/ProfileSpacePolicy.kt 的 Swift 对照：用户空间页签与内容（5 个页签标题、Tab 玻璃透明度 0.24/0.18/0.72、面板 12/28/14/24/40dp、主页分区门控、签名 70 字与 IP 属地清洗）。
enum ProfileSpaceMainTabSpec: String, Equatable, CaseIterable {
    case home = "HOME", dynamic = "DYNAMIC", contribution = "CONTRIBUTION", favorite = "FAVORITE", bangumi = "BANGUMI"

    var title: String {
        switch self {
        case .home: return "主页"
        case .dynamic: return "动态"
        case .contribution: return "投稿"
        case .favorite: return "收藏"
        case .bangumi: return "番剧"
        }
    }
}

struct ProfileSpaceTabChromeSpec: Equatable {
    var rowContainerAlpha: Float = 0
    var controlContainerAlpha: Float = 0.24
    var selectedIndicatorAlpha: Float = 0.18
    var selectedTextAlpha: Float = 1
    var unselectedTextAlpha: Float = 0.72
    var rowHorizontalInsetDp: Int = 2
    var controlHorizontalInsetDp: Int = 2
    var rowVerticalInsetDp: Int = 0
}

struct ProfileSpaceContentPanelSpec: Equatable {
    var horizontalInsetDp: Int = 12
    var topOverlapDp: Int = 28
    var topPaddingDp: Int = 14
    var bottomPaddingDp: Int = 24
    var heroBottomInsetDp: Int = 40
}

func resolveProfileSpaceHomeSectionsSpec(favoriteFolderCount: Int, bangumiCount: Int, coinVideoCount: Int, likeVideoCount: Int, contributionCount: Int, includeDashboardOwnedSections: Bool = true) -> [String] {
    var sections: [String] = []
    if includeDashboardOwnedSections && favoriteFolderCount > 0 { sections.append("FAVORITES") }
    if bangumiCount > 0 { sections.append("BANGUMI") }
    if coinVideoCount > 0 { sections.append("COIN_VIDEOS") }
    if likeVideoCount > 0 { sections.append("LIKE_VIDEOS") }
    if contributionCount > 0 { sections.append("CONTRIBUTIONS") }
    if includeDashboardOwnedSections { sections.append("SERVICES") }
    return sections
}

func resolveProfileContributionContentStateSpec(loadState: String, hasVideos: Bool) -> String {
    if hasVideos { return "CONTENT" }
    switch loadState {
    case "IDLE", "LOADING": return "LOADING"
    case "LOADED": return "EMPTY"
    case "ERROR": return "ERROR"
    default: return "LOADING"
    }
}

func validateProfileSign(_ sign: String) -> String? { sign.count > 70 ? "签名最多支持 70 个字符" : nil }

func resolveProfileIpLocationFromAggregate(tagLocation: String?, rawIpLocation: String?) -> String? {
    if let tag = tagLocation?.trimmingCharacters(in: .whitespacesAndNewlines), !tag.isEmpty { return tag }
    if let ip = rawIpLocation?.trimmingCharacters(in: .whitespacesAndNewlines), !ip.isEmpty { return ip }
    return nil
}

func resolveProfileSpaceIdentityMeta(sign: String, ipLocation: String?, sex: String) -> (signText: String, isPlaceholder: Bool, ipText: String, sexText: String?) {
    let trimmedSign = sign.trimmingCharacters(in: .whitespacesAndNewlines)
    var ip = (ipLocation ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    if let range = ip.range(of: "^IP\\s*[属屬]地\\s*[:：]\\s*", options: .regularExpression) { ip.removeSubrange(range) }
    ip = ip.trimmingCharacters(in: .whitespacesAndNewlines)
    let trimmedSex = sex.trimmingCharacters(in: .whitespacesAndNewlines)
    return (signText: trimmedSign.isEmpty ? "这个人很神秘，什么都没有写" : trimmedSign, isPlaceholder: trimmedSign.isEmpty, ipText: ip.isEmpty ? "IP 属地 · 保密" : "IP 属地 · \(ip)", sexText: (!trimmedSex.isEmpty && trimmedSex != "保密") ? trimmedSex : nil)
}