import Foundation

/// 上游 space/SpaceSelectionChipColorPolicy.kt 的 Swift 对照：空间筛选芯片与关注按钮配色（已关注/本人为中性，未关注为实心主色 CTA）。
struct SpaceSelectionChipColors: Equatable {
    let backgroundColor: AppRGBA
    let textColor: AppRGBA
}

struct SpaceSelectionChipColorScheme: Equatable {
    var primary: AppRGBA = AppRGBA(hex: 0xFB7299)
    var onPrimary: AppRGBA = .white
    var surfaceVariant: AppRGBA = AppRGBA(hex: 0xF1F1F1)
    var onSurfaceVariant: AppRGBA = AppRGBA(hex: 0x666666)
}

func resolveSpaceSelectionChipColors(isSelected: Bool, colorScheme: SpaceSelectionChipColorScheme, unselectedAlpha: Float = 0.5) -> SpaceSelectionChipColors {
    if !isSelected {
        return SpaceSelectionChipColors(
            backgroundColor: colorScheme.surfaceVariant.withAlpha(Double(unselectedAlpha)),
            textColor: colorScheme.onSurfaceVariant
        )
    }
    return SpaceSelectionChipColors(backgroundColor: colorScheme.primary, textColor: colorScheme.onPrimary)
}

func resolveSpaceFollowButtonColors(isFollowed: Bool, colorScheme: SpaceSelectionChipColorScheme, isOwner: Bool = false) -> SpaceSelectionChipColors {
    if isOwner || isFollowed {
        return SpaceSelectionChipColors(backgroundColor: colorScheme.surfaceVariant, textColor: colorScheme.onSurfaceVariant)
    }
    // CTA 保持实心自适应主色；普通芯片用更柔和的填充选中对。
    return SpaceSelectionChipColors(backgroundColor: colorScheme.primary, textColor: colorScheme.onPrimary)
}