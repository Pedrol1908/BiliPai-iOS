import Foundation

/// 上游 AicuNavigationPolicy.kt 的 Swift 对照：Aicu 记录到原生页面目标的映射。
enum AicuCategory: Equatable { case liveDanmaku, comment, other }
struct AicuRecord: Equatable {
    var roomId: String = ""
    var roomName: String = ""
    var upName: String = ""
    var objectId: String = ""
    var id: String = ""
    var rank: Int = 0
    var rootId: String = ""
    var objectType: Int = 0
}
enum AicuNativeTarget: Equatable {
    case live(roomId: String, title: String, uname: String)
    case videoDetail(bvid: String, commentRootRpid: Int64, commentTargetRpid: Int64)
    case dynamicDetail(id: String, commentRootRpid: Int64, commentTargetRpid: Int64)
    case articleDetail(id: Int64, commentRootRpid: Int64, commentTargetRpid: Int64)
}

enum AicuNavigationPolicy {
    private static func positiveId(_ raw: String) -> Int64? {
        guard let value = Int64(raw.trimmingCharacters(in: .whitespacesAndNewlines)), value > 0 else { return nil }
        return value
    }

    static func aicuNativeTarget(category: AicuCategory, record: AicuRecord) -> AicuNativeTarget? {
        if category == .liveDanmaku {
            guard let room = positiveId(record.roomId) else { return nil }
            return .live(roomId: String(room), title: record.roomName, uname: record.upName)
        }
        guard let oid = positiveId(record.objectId) else { return nil }
        let target = category == .comment ? (positiveId(record.id) ?? 0) : 0
        let root = record.rank == 1 ? target : (positiveId(record.rootId) ?? 0)
        switch record.objectType {
        case 1: return .videoDetail(bvid: "av\(oid)", commentRootRpid: root, commentTargetRpid: target)
        case 17: return .dynamicDetail(id: String(oid), commentRootRpid: root, commentTargetRpid: target)
        case 12: return .articleDetail(id: oid, commentRootRpid: root, commentTargetRpid: target)
        default: return nil
        }
    }
}