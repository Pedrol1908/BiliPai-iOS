import Foundation

/// 上游 PlaybackSuperIslandSharePolicy.kt 的 Swift 对照：小米 HyperOS 超级岛分享数据、设备判定与 miui.focus.param.media JSON。
let EXTRA_MIUI_FOCUS_PARAM_MEDIA = "miui.focus.param.media"
private let MAX_ISLAND_TITLE_LENGTH = 80
private let MAX_ISLAND_CONTENT_LENGTH = 120

struct PlaybackSuperIslandShareData: Equatable {
    let title: String
    let content: String
    let shareContent: String
}

enum PlaybackSuperIslandSharePolicy {
    static func isXiaomiHyperIslandDevice(manufacturer: String? = nil, brand: String? = nil) -> Bool {
        [manufacturer, brand].contains { raw in
            let normalized = (raw ?? "").trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            return normalized == "xiaomi" || normalized == "redmi" || normalized == "poco"
        }
    }

    private static func prefix(_ text: String, _ maxLength: Int) -> String {
        String(text.prefix(maxLength))
    }

    static func resolvePlaybackSuperIslandShareData(isLiveMode: Bool, bvid: String?, roomId: Int64, title: String, owner: String) -> PlaybackSuperIslandShareData? {
        let cleanOwner = owner.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        if isLiveMode {
            if roomId <= 0 { return nil }
            let displayTitle = prefix(cleanTitle.isEmpty ? "直播间 \(roomId)" : cleanTitle, MAX_ISLAND_TITLE_LENGTH)
            let displayContent = prefix(cleanOwner.isEmpty ? "哔哩哔哩直播" : cleanOwner, MAX_ISLAND_CONTENT_LENGTH)
            return PlaybackSuperIslandShareData(title: displayTitle, content: displayContent, shareContent: "https://live.bilibili.com/\(roomId)")
        }
        let cleanBvid = (bvid ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        if cleanBvid.isEmpty { return nil }
        let payloadTitle = cleanTitle.isEmpty ? "哔哩哔哩视频" : cleanTitle
        let displayTitle = prefix(payloadTitle, MAX_ISLAND_TITLE_LENGTH)
        let displayContent = prefix(cleanOwner.isEmpty ? "哔哩哔哩视频" : "UP主：" + cleanOwner, MAX_ISLAND_CONTENT_LENGTH)
        return PlaybackSuperIslandShareData(title: displayTitle, content: displayContent, shareContent: "https://www.bilibili.com/video/\(cleanBvid)")
    }

    static func resolveMediaMetadataSuperIslandShareData(bvidFromExtras: String?, mediaId: String?, metadataTitle: String?, metadataArtist: String?, fallbackBvid: String? = nil, fallbackTitle: String = "", fallbackOwner: String = "") -> PlaybackSuperIslandShareData? {
        let bvidFromMediaId = mediaId?.components(separatedBy: ":").first?.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalizedMediaId = (bvidFromMediaId ?? "").lowercased().hasPrefix("bv") ? bvidFromMediaId : nil
        let bvid = (bvidFromExtras?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false ? bvidFromExtras : nil) ?? normalizedMediaId ?? fallbackBvid
        let title = (metadataTitle?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false ? metadataTitle : nil) ?? fallbackTitle
        let owner = (metadataArtist?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false ? metadataArtist : nil) ?? fallbackOwner
        return resolvePlaybackSuperIslandShareData(isLiveMode: false, bvid: bvid, roomId: 0, title: title, owner: owner)
    }

    static func buildMiuiFocusMediaIslandParamJson(shareData: PlaybackSuperIslandShareData) -> String {
        let root: [String: Any] = [
            "param_v2": [
                "param_island": [
                    "shareData": [
                        "title": shareData.title,
                        "content": shareData.content,
                        "shareContent": shareData.shareContent,
                    ]
                ]
            ]
        ]
        guard let data = try? JSONSerialization.data(withJSONObject: root, options: []), let text = String(data: data, encoding: .utf8) else { return "{}" }
        return text
    }

    static func resolvePlaybackSuperIslandMediaParamJson(isLiveMode: Bool, bvid: String?, roomId: Int64, title: String, owner: String, manufacturer: String? = nil, brand: String? = nil) -> String? {
        if !isXiaomiHyperIslandDevice(manufacturer: manufacturer, brand: brand) { return nil }
        guard let shareData = resolvePlaybackSuperIslandShareData(isLiveMode: isLiveMode, bvid: bvid, roomId: roomId, title: title, owner: owner) else { return nil }
        return buildMiuiFocusMediaIslandParamJson(shareData: shareData)
    }
}