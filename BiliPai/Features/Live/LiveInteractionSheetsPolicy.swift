import Foundation

/// 上游 live/components/LiveInteractionSheets.kt 的 Swift 对照：直播间互动弹层（屏蔽设置弹窗两页签规则/名单、未登录提示与不可编辑、添加按钮需登录且未更新中）。
struct LiveDmBlockSheetSpec: Equatable {
    var loggedIn: Bool
    var isUpdatingRules: Bool
    var pageCount: Int = 2
    var keywordCount: Int
    var blockedUserCount: Int
    var globalRuleEnabled: Bool
    var blockImageOnlyDanmaku: Bool
    var canAdd: Bool
    var canEditRules: Bool
    var showsLoginSyncHint: Bool
}

func resolveLiveDmBlockSheetSpec(shieldInfoKeywordCount: Int, blockedUserCount: Int, isLoggedIn: Bool, isUpdatingRules: Bool, globalEnabled: Bool, blockImageOnlyDanmaku: Bool) -> LiveDmBlockSheetSpec {
    LiveDmBlockSheetSpec(loggedIn: isLoggedIn, isUpdatingRules: isUpdatingRules, keywordCount: max(shieldInfoKeywordCount, 0), blockedUserCount: max(blockedUserCount, 0), globalRuleEnabled: globalEnabled, blockImageOnlyDanmaku: blockImageOnlyDanmaku, canAdd: isLoggedIn && !isUpdatingRules, canEditRules: isLoggedIn && !isUpdatingRules, showsLoginSyncHint: !isLoggedIn)
}

func shouldPresentLiveDmBlockSheet(visible: Bool, shieldInfoAvailable: Bool) -> Bool { visible }