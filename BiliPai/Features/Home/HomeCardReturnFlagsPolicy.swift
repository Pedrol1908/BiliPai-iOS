import Foundation

/// 上游 home/HomeCardReturnFlags.kt 的 Swift 对照：只有匹配来源的卡片参与封面与文字交接，整页返回许可不作为每张卡片的视觉参数。
struct HomeCardReturnFlags: Equatable {
    var returning: Bool = false
    var quickReturn: Bool = false
}

enum HomeCardReturnFlagsPolicy {
    static let idle = HomeCardReturnFlags()

    static func isSharedReturnTarget(bvid: String, sourceRoute: String, sourceKey: String?) -> Bool {
        guard let key = sourceKey, !key.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return false }
        let normalizedBvid = bvid.trimmingCharacters(in: .whitespacesAndNewlines)
        if normalizedBvid.isEmpty { return false }
        let route = sourceRoute.trimmingCharacters(in: .whitespacesAndNewlines)
        return key == normalizedBvid || key == route + ":" + normalizedBvid || key.hasSuffix(":" + normalizedBvid)
    }

    static func resolve(bvid: String, sourceRoute: String, sourceKey: String?, returning: Bool, quickReturn: Bool) -> HomeCardReturnFlags {
        if returning && isSharedReturnTarget(bvid: bvid, sourceRoute: sourceRoute, sourceKey: sourceKey) {
            return HomeCardReturnFlags(returning: true, quickReturn: quickReturn)
        }
        return idle
    }
}