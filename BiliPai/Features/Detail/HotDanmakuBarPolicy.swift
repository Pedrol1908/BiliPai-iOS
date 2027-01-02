import Foundation

/// 上游 video/ui/overlay/HotDanmakuBar.kt 的 Swift 对照：高能弹幕条（热门弹幕列表、当前项、收藏/点赞图标切换、最大宽度与单行省略、描边阴影文字）。
struct HotDanmakuItemSpec: Equatable {
    var id: String
    var text: String
    var timeMs: Int64
    var liked: Bool
}

struct HotDanmakuBarSpec: Equatable {
    var visible: Bool
    var items: [HotDanmakuItemSpec]
    var currentIndex: Int
    var maxWidthDp: Float = 240
    var singleLineEllipsis: Bool = true
    var usesShadowText: Bool = true
    var allowsLike: Bool
}

func resolveHotDanmakuBarSpec(items: [(id: String, text: String, timeMs: Int64, liked: Bool)], currentIndex: Int) -> HotDanmakuBarSpec {
    let specs = items.map { HotDanmakuItemSpec(id: $0.id, text: $0.text, timeMs: $0.timeMs, liked: $0.liked) }
    return HotDanmakuBarSpec(visible: !specs.isEmpty, items: specs, currentIndex: specs.isEmpty ? 0 : min(max(currentIndex, 0), specs.count - 1), allowsLike: !specs.isEmpty)
}

func resolveHotDanmakuNextIndex(currentIndex: Int, count: Int) -> Int {
    guard count > 0 else { return 0 }
    return (min(max(currentIndex, 0), count - 1) + 1) % count
}