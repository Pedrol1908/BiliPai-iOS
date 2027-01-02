import Foundation

/// 上游 settings/screen/KeyboardShortcutsSettingsScreen.kt 的 Swift 对照：键盘快捷键设置页（15 个自定义槽位标题、键位标签行与自定义/默认标记）。
let KEYBOARD_SHORTCUT_SLOT_TITLES: [String: String] = [
    "AppOpenSearch": "打开搜索",
    "AppOpenSettings": "打开设置",
    "PlayerPlayPause": "播放/暂停",
    "PlayerTheaterMode": "剧场模式",
    "PlayerFullscreen": "全屏",
    "PlayerMute": "静音",
    "PlayerDanmaku": "弹幕开关",
    "PlayerLike": "点赞",
    "PlayerCoin": "投币",
    "PlayerFavorite": "收藏",
    "PlayerTriple": "三连",
    "PlayerScreenshot": "截图",
    "PlayerLock": "锁屏",
    "PlayerPreviousPart": "上一分P",
    "PlayerNextPart": "下一分P",
]

struct KeyboardShortcutDisplayRowSpec: Equatable {
    var title: String
    var keysLabel: String
    var slot: String?
    var isCustomized: Bool
}

func resolveKeyboardShortcutSlotTitle(_ slot: String) -> String { KEYBOARD_SHORTCUT_SLOT_TITLES[slot] ?? slot }

func resolveKeyboardShortcutDisplayRowsSpec(customBindings: [String: [String]]) -> [KeyboardShortcutDisplayRowSpec] {
    KEYBOARD_SHORTCUT_SLOT_TITLES.keys.sorted().map { slot in
        let keys = customBindings[slot] ?? []
        return KeyboardShortcutDisplayRowSpec(title: resolveKeyboardShortcutSlotTitle(slot), keysLabel: keys.joined(separator: " + "), slot: slot, isCustomized: !keys.isEmpty)
    }
}

func shouldConfirmKeyboardShortcutClear(customizedCount: Int) -> Bool { customizedCount > 0 }