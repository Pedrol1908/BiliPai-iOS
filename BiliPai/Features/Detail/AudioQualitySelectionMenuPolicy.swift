import Foundation

/// 上游 video/ui/components/AudioQualitySelectionMenu.kt 的 Swift 对照：音质菜单与 Hi-Res/杜比徽章配色、选中判定与条目摘要。
let HI_RES_BADGE_TEXT_COLOR: UInt32 = 0xFFFFD36A
let HI_RES_BADGE_BG_COLOR: UInt32 = 0xFF332A14
let DOLBY_BADGE_TEXT_COLOR: UInt32 = 0xFF8DCDFF
let DOLBY_BADGE_BG_COLOR: UInt32 = 0xFF142A3A

struct AudioQualityMenuItemInput: Equatable {
    var preferenceId: Int
    var label: String
    var codecDescription: String = ""
    var enabled: Bool = true
}

struct AudioQualityMenuRow: Equatable {
    var index: Int
    var label: String
    var summary: String?
    var selected: Bool
    var enabled: Bool
}

func resolveAudioQualityMenuRows(options: [AudioQualityMenuItemInput], selectedAudioQuality: Int) -> [AudioQualityMenuRow] {
    options.enumerated().map { index, option in
        let summary = option.codecDescription.trimmingCharacters(in: .whitespacesAndNewlines)
        return AudioQualityMenuRow(index: index, label: option.label, summary: summary.isEmpty ? nil : summary, selected: option.preferenceId == selectedAudioQuality, enabled: option.enabled)
    }
}

struct AudioFormatBadgeSpec: Equatable {
    var text: String
    var accentColorHex: UInt32
    var backgroundColorHex: UInt32
    var backgroundAlpha: Float = 0.9
    var borderWidthDp: Float = 0.75
    var horizontalPaddingDp: Int = 4
    var verticalPaddingDp: Int = 2
}

func resolveHiResBadgeSpec() -> AudioFormatBadgeSpec {
    AudioFormatBadgeSpec(text: "Hi-Res", accentColorHex: HI_RES_BADGE_TEXT_COLOR, backgroundColorHex: HI_RES_BADGE_BG_COLOR)
}

func resolveDolbyBadgeSpec() -> AudioFormatBadgeSpec {
    AudioFormatBadgeSpec(text: "DOLBY", accentColorHex: DOLBY_BADGE_TEXT_COLOR, backgroundColorHex: DOLBY_BADGE_BG_COLOR)
}