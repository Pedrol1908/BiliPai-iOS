import Foundation

/// 上游 video/ui/components/QualityMenu.kt 的 Swift 对照：清晰度选择菜单（是否可切换、登录/VIP 解锁提示、选中项、居中弹出与关闭）。
struct QualityMenuItemSpec: Equatable {
    var index: Int
    var qualityId: Int
    var label: String
    var selected: Bool
    var switchable: Bool
    var requiresVip: Bool
}

func resolveQualityMenuUnlockGuidance(qualityIds: [Int], switchableIds: [Int], isLoggedIn: Bool, isVip: Bool) -> String? {
    let hasLocked = qualityIds.contains { !switchableIds.contains($0) }
    if !hasLocked { return nil }
    if !isLoggedIn { return "登录后可切换清晰度" }
    if !isVip { return "开通大会员后可切换清晰度" }
    return nil
}

func resolveQualityMenuItems(qualities: [String], qualityIds: [Int], switchableIds: [Int], currentQuality: String, vipQualityIds: Set<Int> = []) -> [QualityMenuItemSpec] {
    qualities.enumerated().map { index, label in
        let id = index < qualityIds.count ? qualityIds[index] : index
        return QualityMenuItemSpec(index: index, qualityId: id, label: label, selected: label == currentQuality, switchable: switchableIds.isEmpty || switchableIds.contains(id), requiresVip: vipQualityIds.contains(id))
    }
}

func shouldShowQualityMenuTitle() -> Bool { false }