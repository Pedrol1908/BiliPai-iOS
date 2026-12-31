import Foundation

/// 上游 dynamic/model/LiveContentModels.kt 的 Swift 对照：动态直播内容 JSON 模型（live_rcmd.content 嵌套 JSON）。
struct LiveContentInfo: Codable, Equatable {
    var live_play_info: LivePlayInfo? = nil
    var type: Int = 0
}

struct LivePlayInfo: Codable, Equatable {
    var title: String = ""
    var cover: String = ""
    var online: Int? = nil
    var room_id: Int64 = 0
    var area_name: String = ""
    var parent_area_name: String = ""
    var uid: Int64 = 0
    var link: String = ""
    var watched_show: WatchedShow? = nil
}

struct WatchedShow: Codable, Equatable {
    var num: Int = 0
    var text_small: String = ""
    var text_large: String = ""
}