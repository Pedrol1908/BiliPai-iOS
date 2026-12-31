import Foundation

/// 上游 VideoNoteTagPolicy.kt 的 Swift 对照：视频笔记时间戳标签编码。
struct VideoNoteTimestampBlock: Equatable {
    let cid: Int
    let index: Int
    let seconds: Int
    let pos: Int
}

enum VideoNoteTagPolicy {
    static func encodeTags(blocks: [VideoNoteTimestampBlock]) -> String {
        let array: [[String: Int]] = blocks.map { block in
            ["cid": block.cid, "status": 0, "index": block.index, "seconds": block.seconds, "pos": block.pos]
        }
        guard let data = try? JSONSerialization.data(withJSONObject: array, options: []),
              let string = String(data: data, encoding: .utf8) else { return "[]" }
        return string
    }
}