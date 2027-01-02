import Foundation

/// 上游 profile/ProfileLedgerNavigation.kt 的 Swift 对照：个人中心明细/评论入口菜单动作（按可用回调动态生成）。
enum ProfileLedgerNavigationAccountLedgerKind: String, CaseIterable, Equatable {
    case coin = "coin", favorite = "favorite", follow = "follow", history = "history", like = "like", upload = "upload"

    var title: String {
        switch self {
        case .coin: return "硬币明细"
        case .favorite: return "收藏明细"
        case .follow: return "关注明细"
        case .history: return "历史记录"
        case .like: return "点赞明细"
        case .upload: return "投稿明细"
        }
    }
}

struct ProfileLedgerMenuAction: Equatable {
    var label: String
    var kind: String
}

/// open 为空时不生成账本动作；openComments 为空时不生成“我的评论”。
func resolveProfileLedgerMenuActions(hasLedgerOpen: Bool, hasCommentsOpen: Bool) -> [ProfileLedgerMenuAction] {
    var actions: [ProfileLedgerMenuAction] = []
    if hasLedgerOpen {
        for kind in ProfileLedgerNavigationAccountLedgerKind.allCases { actions.append(ProfileLedgerMenuAction(label: kind.title, kind: kind.rawValue)) }
    }
    if hasCommentsOpen { actions.append(ProfileLedgerMenuAction(label: "我的评论", kind: "comments")) }
    return actions
}

func shouldShowProfileLedgerEntry(hasOpenCallback: Bool, ledgerKind: ProfileLedgerNavigationAccountLedgerKind) -> Bool { hasOpenCallback && ledgerKind.title.isEmpty == false }