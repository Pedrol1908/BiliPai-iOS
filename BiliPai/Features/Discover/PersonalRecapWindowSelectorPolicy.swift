import Foundation

/// 上游 list/PersonalRecapWindowSelector.kt 的 Swift 对照：年度回顾时间窗选择器（全部窗口横向可选、最小高度 48dp、12/8dp 内边距、Tab 角色）。
enum PersonalRecapWindow: String, CaseIterable, Equatable {
    case week, month, quarter, year, all

    var localizedLabel: String {
        switch self {
        case .week: return "本周"
        case .month: return "本月"
        case .quarter: return "本季度"
        case .year: return "今年"
        case .all: return "全部"
        }
    }
}

struct PersonalRecapWindowChipSpec: Equatable {
    var window: PersonalRecapWindow
    var label: String
    var selected: Bool
    var minHeightDp: Int = 48
    var horizontalPaddingDp: Int = 12
    var verticalPaddingDp: Int = 8
    var role: String = "Tab"
    var clippedCircle: Bool = true
}

func resolvePersonalRecapWindowChips(selected: PersonalRecapWindow) -> [PersonalRecapWindowChipSpec] {
    PersonalRecapWindow.allCases.map { entry in
        PersonalRecapWindowChipSpec(window: entry, label: entry.localizedLabel, selected: entry == selected)
    }
}

func shouldSelectPersonalRecapWindow(current: PersonalRecapWindow, tapped: PersonalRecapWindow) -> Bool { current != tapped }