import Foundation

/// 上游 settings/BiliPaiIconLiveColorEditor.kt 的 Swift 对照：B 站图标实时配色（精确 ARGB 432px 位图画布、桌面快捷方式 id bilipai_exact_fg_bg 与固定门控）。
let EXACT_SHORTCUT_BITMAP_SIZE_PX = 432

struct BiliPaiIconLiveColorSpec: Equatable {
    var foregroundArgb: Int
    var backgroundArgb: Int
    var bitmapSizePx: Int = EXACT_SHORTCUT_BITMAP_SIZE_PX
    var shortcutId: String
    var canPinShortcut: Bool
}

func resolveBiliPaiIconLiveColorSpec(foregroundArgb: Int, backgroundArgb: Int, pinSupported: Bool) -> BiliPaiIconLiveColorSpec {
    let fgHex = String(format: "%06x", foregroundArgb & 0xFFFFFF)
    let bgHex = String(format: "%06x", backgroundArgb & 0xFFFFFF)
    return BiliPaiIconLiveColorSpec(foregroundArgb: foregroundArgb | 0xFF000000, backgroundArgb: backgroundArgb | 0xFF000000, shortcutId: "bilipai_exact_\(fgHex)_\(bgHex)", canPinShortcut: pinSupported)
}

func replaceAlphaWithOpaque(_ colorArgb: Int) -> Int { colorArgb | 0xFF000000 }