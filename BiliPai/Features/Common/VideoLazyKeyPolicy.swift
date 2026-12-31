import Foundation

/// 上游 VideoLazyKeyPolicy.kt 的 Swift 对照：
/// 推荐流可能重复返回同一 BV，列表渲染 key 追加位置索引保证唯一。
enum VideoLazyKeyPolicy {
    static func resolveIndexedVideoLazyKey(
        namespace: String,
        index: Int,
        bvid: String?,
        id: Int64 = 0,
        aid: Int64 = 0,
        cid: Int64 = 0
    ) -> String {
        let trimmed = (bvid ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let identity: String
        if !trimmed.isEmpty {
            identity = trimmed
        } else if id > 0 {
            identity = "id_\(id)"
        } else if aid > 0 {
            identity = "aid_\(aid)"
        } else if cid > 0 {
            identity = "cid_\(cid)"
        } else {
            identity = "unknown"
        }
        return "\(namespace)_\(identity)_\(max(index, 0))"
    }
}