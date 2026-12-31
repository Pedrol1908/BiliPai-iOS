import Foundation

/// 上游 live/LiveListTabColorPolicy.kt 的 Swift 对照：直播列表 Tab 配色完全由主题色派生（无硬编码色值）。
struct LiveListTabColors: Equatable {
    let selectedContainerColor: AppRGBA
    let selectedContentColor: AppRGBA
    let unselectedContainerColor: AppRGBA
    let unselectedContentColor: AppRGBA
}

struct LiveListTabColorScheme: Equatable {
    var primary: AppRGBA = AppRGBA(hex: 0xFB7299)
    var onPrimary: AppRGBA = .white
    var surfaceVariant: AppRGBA = AppRGBA(hex: 0xF1F1F1)
    var onSurfaceVariant: AppRGBA = AppRGBA(hex: 0x666666)
}

func resolveLiveListTabColors(colorScheme: LiveListTabColorScheme) -> LiveListTabColors {
    LiveListTabColors(
        selectedContainerColor: colorScheme.primary,
        selectedContentColor: colorScheme.onPrimary,
        unselectedContainerColor: colorScheme.surfaceVariant,
        unselectedContentColor: colorScheme.onSurfaceVariant
    )
}