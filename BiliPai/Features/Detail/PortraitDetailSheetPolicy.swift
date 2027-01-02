import Foundation

/// 上游 video/ui/pager/PortraitDetailSheet.kt 的 Swift 对照：竖屏详情抽屉（合集选择芯片分组、选中态高亮 0.14 强调色透明度与空分组隐藏）。
struct PortraitCollectionChipSpec: Equatable { var key: String; var label: String; var selected: Bool }

func resolvePortraitCollectionSectionVisible(chipCount: Int) -> Bool { chipCount > 0 }

func resolvePortraitCollectionChipAppearance(selected: Bool) -> (usesAccentTint: Bool, accentAlpha: Float) {
    (usesAccentTint: selected, accentAlpha: selected ? 0.14 : 0)
}

func resolvePortraitCollectionChipsSpec(options: [(key: String, label: String)], selectedKey: String?) -> [PortraitCollectionChipSpec] {
    options.map { PortraitCollectionChipSpec(key: $0.key, label: $0.label, selected: $0.key == selectedKey) }
}