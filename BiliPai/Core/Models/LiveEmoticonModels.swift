import Foundation

// MARK: - 直播间表情包（适配上游 LiveEmoticonModels.kt）
struct LiveDanmakuEmoticon: Codable, Identifiable {
    var id: String { emoticonUnique?.isEmpty == false ? (emoticonUnique ?? "") : (url ?? emoji ?? UUID().uuidString) }
    let emoji: String?
    let url: String?
    let des: String?
    let emoticonUnique: String?
    let width: FlexibleInt?
    let height: FlexibleInt?
}

struct EmoticonPkg: Codable, Identifiable {
    var id: Int { pkgId?.value ?? 0 }
    let pkgId: FlexibleInt?
    let pkgName: String?
    let pkgType: FlexibleInt?
    let emoticons: [LiveDanmakuEmoticon]?
}

struct LiveEmoticonData: Codable {
    let data: [EmoticonPkg]?
}
