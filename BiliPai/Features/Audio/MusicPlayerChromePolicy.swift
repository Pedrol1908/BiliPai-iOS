import Foundation

/// 上游 MusicPlayerChromePolicy.kt 的 Swift 对照：音乐播放器界面风格与按钮尺寸。
enum MusicUiStyle: Equatable { case material3, miuix }
enum MusicCoverStyle: Equatable { case appleMusicCard, appleMusicSquare, turntable }
struct MusicPlayerChromeSpec: Equatable {
    let uiStyle: MusicUiStyle
    let glassEnabled: Bool
    let usePaletteImmersiveBackdrop: Bool
    let coverShapeIsCircle: Bool
    let horizontalPaddingDp: Int
    let playButtonSizeDp: Int
    let skipButtonSizeDp: Int
    let coverStyle: MusicCoverStyle
}

enum MusicPlayerChromePolicy {
    static func resolveMusicPlayerChromeSpec(uiStyle: MusicUiStyle, glassEnabled: Bool, coverStyle: MusicCoverStyle = .appleMusicCard) -> MusicPlayerChromeSpec {
        MusicPlayerChromeSpec(uiStyle: uiStyle, glassEnabled: glassEnabled, usePaletteImmersiveBackdrop: true, coverShapeIsCircle: true, horizontalPaddingDp: 16, playButtonSizeDp: uiStyle == .miuix ? 68 : 76, skipButtonSizeDp: uiStyle == .miuix ? 48 : 56, coverStyle: coverStyle)
    }
}