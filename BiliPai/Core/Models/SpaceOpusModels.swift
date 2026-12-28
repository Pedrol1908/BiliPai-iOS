import Foundation

/// 空间图文卡片（适配上游 SpaceOpusApi / SpaceArticleItem 子集）
struct SpaceOpusCover {
    let url: String
    let width: Int
    let height: Int
    var aspectRatio: Double {
        guard width > 0, height > 0 else { return 1.0 }
        return Double(width) / Double(height)
    }
}

struct SpaceOpusItem: Identifiable {
    let id: Int64
    let title: String
    let cover: SpaceOpusCover?
    let darkCover: SpaceOpusCover?
    let displayStats: [String]
    let jumpURL: String
}

struct SpaceOpusCollection: Identifiable {
    let id: Int64
    let title: String
    let cover: String
    let subtitle: String
}

struct SpaceOpusPage {
    let items: [SpaceOpusItem]
    let next: String
    let collections: [SpaceOpusCollection]
}