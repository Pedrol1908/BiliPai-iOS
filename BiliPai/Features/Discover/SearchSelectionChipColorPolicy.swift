import Foundation

/// 上游 search/SearchSelectionChipColorPolicy.kt 的 Swift 对照：搜索筛选芯片选中用实心强调色，未选中用 surfaceVariant 半透明。
struct SearchSelectionChipColors: Equatable {
    let backgroundColor: AppRGBA
    let textColor: AppRGBA
}

struct SearchSelectionChipColorScheme: Equatable {
    var primary: AppRGBA = AppRGBA(hex: 0xFB7299)
    var onPrimary: AppRGBA = .white
    var surfaceVariant: AppRGBA = AppRGBA(hex: 0xF1F1F1)
    var onSurfaceVariant: AppRGBA = AppRGBA(hex: 0x666666)
}

func resolveSearchSelectionChipColors(isSelected: Bool, colorScheme: SearchSelectionChipColorScheme, unselectedAlpha: Float = 0.6) -> SearchSelectionChipColors {
    if !isSelected {
        return SearchSelectionChipColors(
            backgroundColor: colorScheme.surfaceVariant.withAlpha(Double(unselectedAlpha)),
            textColor: colorScheme.onSurfaceVariant
        )
    }
    return SearchSelectionChipColors(backgroundColor: colorScheme.primary, textColor: colorScheme.onPrimary)
}