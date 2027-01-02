import Foundation

/// 上游 web/PublicWebLinkPreviews.kt 的 Swift 对照：公开网页链接预览（9 类目标徽标文案、直播中区分、网页即时阅读/卡片切换与 7 种图标语义）。
enum PublicLinkPreviewKindSpec: String, Equatable, CaseIterable {
    case video = "VIDEO", live = "LIVE", bangumi = "BANGUMI", space = "SPACE", article = "ARTICLE", articleCollection = "ARTICLE_COLLECTION", favoriteFolder = "FAVORITE_FOLDER", toy = "TOY", web = "WEB"
}

func resolvePublicLinkPreviewBadgeLabelSpec(kind: PublicLinkPreviewKindSpec, isLiveActive: Bool = false, canOpenInReader: Bool = false) -> String {
    switch kind {
    case .video: return "视频"
    case .live: return isLiveActive ? "直播中" : "直播"
    case .bangumi: return "番剧"
    case .space: return "空间"
    case .article: return "专栏"
    case .articleCollection: return "合集"
    case .favoriteFolder: return "收藏夹"
    case .toy: return "小玩具"
    case .web: return canOpenInReader ? "即时阅读" : "网页"
    }
}

func resolvePublicLinkPreviewBadgeIconNameSpec(_ kind: PublicLinkPreviewKindSpec) -> String {
    switch kind {
    case .video: return "play"
    case .live, .bangumi: return "tv"
    case .space: return "person"
    case .article, .articleCollection: return "bookmark"
    case .favoriteFolder: return "folder"
    case .web, .toy: return "link"
    }
}

func isPublicLinkPreviewBilibiliTargetSpec(lookupPresent: Bool, isShortLink: Bool, isToyPage: Bool) -> Bool {
    lookupPresent || isShortLink || isToyPage
}