import Foundation

/// 上游 live/components/LiveShareToMessageSheet.kt 的 Swift 对照：直播分享到消息面板（payload 参数与默认值、成功结果文案资源 w12_live_shared_to_count_fmt）。
let LIVE_SHARE_SUCCESS_MESSAGE_RESOURCE = "w12_live_shared_to_count_fmt"

struct LiveSharePayloadSpec: Equatable {
    let roomId: Int64
    let roomTitle: String
    let cover: String
    let author: String
    let authorId: Int64
}

func resolveLiveSharePayloadSpec(roomId: Int64, roomTitle: String, cover: String = "", author: String = "", authorId: Int64 = 0) -> LiveSharePayloadSpec {
    LiveSharePayloadSpec(roomId: roomId, roomTitle: roomTitle, cover: cover, author: author, authorId: authorId)
}

func resolveLiveShareSuccessMessageSpec(sharedCount: String) -> String {
    "已分享给 \(sharedCount) 位好友"
}