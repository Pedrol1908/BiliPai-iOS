import Foundation

/// 上游 video/ui/components/FavoriteFolderMenuSource.kt 的 Swift 对照：收藏夹菜单来源锚点（播放器/详情两个来源随页面保留，仅记录实际触碰入口）。
enum FavoriteFolderMenuControl: String, Equatable {
    case player = "PLAYER", detail = "DETAIL"
}

final class FavoriteFolderMenuAnchor {
    let playerSource: String
    let detailSource: String
    var source: String? = nil

    init(playerSource: String = "player", detailSource: String = "detail") {
        self.playerSource = playerSource; self.detailSource = detailSource
    }

    func sourceFor(_ control: FavoriteFolderMenuControl) -> String {
        control == .player ? playerSource : detailSource
    }
}

func resolveFavoriteFolderMenuSource(anchor: FavoriteFolderMenuAnchor?, glassMenuAvailable: Bool, control: FavoriteFolderMenuControl) -> String? {
    guard let anchor = anchor, glassMenuAvailable else { return nil }
    return anchor.sourceFor(control)
}

/// 仅记录实际触碰入口，不消费事件（保留收藏点击与长按手势）。
func recordFavoriteFolderMenuTouch(anchor: FavoriteFolderMenuAnchor?, control: FavoriteFolderMenuControl, consumesEvent: Bool = false) {
    guard let anchor = anchor else { return }
    anchor.source = anchor.sourceFor(control)
    _ = consumesEvent
}