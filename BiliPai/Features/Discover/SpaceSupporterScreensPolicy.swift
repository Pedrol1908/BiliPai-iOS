import Foundation

/// 上游 space/SpaceSupporterScreens.kt 的 Swift 对照：UP 主充电排行与支持者页（全部 = -1 的档位标签、成员数档位名、初始总数与空/错态）。
struct SpaceSupporterLevelTabSpec: Equatable {
    var privilegeType: Int
    var title: String
    var memberTotal: Int
}

struct SpaceSupporterScreensSpec: Equatable {
    var upName: String
    var initialCount: Int
    var selectedPrivilegeType: Int
    var levelTabs: [SpaceSupporterLevelTabSpec]
    var showsEmptyState: Bool
    var showsErrorState: Bool
}

func resolveSpaceSupporterScreensSpec(upName: String, count: Int, tabs: [(privilegeType: Int, name: String, memberTotal: Int)], selectedPrivilegeType: Int?, isLoading: Bool, errorMessage: String?, memberCount: Int) -> SpaceSupporterScreensSpec {
    let levels = tabs.map { SpaceSupporterLevelTabSpec(privilegeType: $0.privilegeType, title: "\($0.name)(\($0.memberTotal))", memberTotal: max($0.memberTotal, 0)) }
    let selected = selectedPrivilegeType ?? -1
    let error = errorMessage?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return SpaceSupporterScreensSpec(upName: upName, initialCount: max(count, 0), selectedPrivilegeType: selected, levelTabs: levels, showsEmptyState: !isLoading && error.isEmpty && memberCount == 0, showsErrorState: !isLoading && !error.isEmpty)
}

func spaceSupporterSelectedTabValue(_ selectedPrivilegeType: Int?) -> Int { selectedPrivilegeType ?? -1 }