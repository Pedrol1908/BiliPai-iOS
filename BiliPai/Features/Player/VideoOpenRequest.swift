import Foundation

/// 上游 video/VideoOpenRequest.kt 的 Swift 对照：视频入口数据模型、系统卡片转场竖屏修正与字典序列化。
struct VideoOpenRequest: Equatable {
    var bvid: String
    var cid: Int64 = 0
    var coverUrl: String = ""
    var startAudio: Bool = false
    var autoPortrait: Bool = false
    var fullscreen: Bool = false
    var resumePositionMs: Int64 = 0
    var commentRootRpid: Int64 = 0
    var commentTargetRpid: Int64 = 0
    var initialVertical: Bool = false
    var directPortraitEntry: Bool = false
    var initialRoute: String = ""
    var title: String = ""
    var linkStartPositionMs: Int64? = nil

    /// 系统卡片转场只补竖屏方向，是否直达全屏跟「竖屏直达」设置走。
    func forSystemCardTransition(isVerticalVideo: Bool? = nil, directPortraitEntryEnabled: Bool = false) -> VideoOpenRequest {
        let vertical = isVerticalVideo ?? initialVertical
        if !vertical || startAudio || !initialRoute.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || commentRootRpid > 0 || commentTargetRpid > 0 || linkStartPositionMs != nil {
            return self
        }
        var copy = self
        copy.initialVertical = true
        copy.autoPortrait = directPortraitEntryEnabled
        copy.directPortraitEntry = directPortraitEntryEnabled
        copy.fullscreen = false
        return copy
    }

    /// 窗口首栈路由：视频入口按视频键展开，非视频入口原样携带路由。
    func toInitialRoute() -> String {
        let trimmed = initialRoute.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty { return initialRoute }
        return "bilipai://video/\(bvid)?cid=\(cid)"
    }

    func toDictionary() -> [String: Any] {
        var dict: [String: Any] = [
            "bvid": bvid,
            "cid": cid,
            "cover": coverUrl,
            "title": title,
            "startAudio": startAudio,
            "autoPortrait": autoPortrait,
            "fullscreen": fullscreen,
            "resumePositionMs": resumePositionMs,
            "commentRootRpid": commentRootRpid,
            "commentTargetRpid": commentTargetRpid,
            "initialVertical": initialVertical,
            "directPortraitEntry": directPortraitEntry,
            "initial_route": initialRoute
        ]
        if let linkStartPositionMs { dict["linkStartPositionMs"] = linkStartPositionMs }
        return dict
    }

    static func fromDictionary(_ dict: [String: Any]) -> VideoOpenRequest? {
        let bvid = dict["bvid"] as? String ?? ""
        let initialRoute = dict["initial_route"] as? String ?? ""
        if bvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && initialRoute.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return nil }
        let linkRaw = (dict["linkStartPositionMs"] as? NSNumber)?.int64Value ?? -1
        return VideoOpenRequest(
            bvid: bvid,
            cid: (dict["cid"] as? NSNumber)?.int64Value ?? 0,
            coverUrl: dict["cover"] as? String ?? "",
            startAudio: dict["startAudio"] as? Bool ?? false,
            autoPortrait: dict["autoPortrait"] as? Bool ?? false,
            fullscreen: dict["fullscreen"] as? Bool ?? false,
            resumePositionMs: (dict["resumePositionMs"] as? NSNumber)?.int64Value ?? 0,
            commentRootRpid: (dict["commentRootRpid"] as? NSNumber)?.int64Value ?? 0,
            commentTargetRpid: (dict["commentTargetRpid"] as? NSNumber)?.int64Value ?? 0,
            initialVertical: dict["initialVertical"] as? Bool ?? false,
            directPortraitEntry: dict["directPortraitEntry"] as? Bool ?? false,
            initialRoute: initialRoute,
            title: dict["title"] as? String ?? "",
            linkStartPositionMs: linkRaw >= 0 ? linkRaw : nil
        )
    }
}