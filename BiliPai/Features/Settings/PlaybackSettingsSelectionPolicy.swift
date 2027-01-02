import Foundation

/// 上游 settings/PlaybackSettingsSelectionPolicy.kt 的 Swift 对照：分段选中索引/标签、省流画质上限、滑动切换阈值、默认画质/音质选项与副标题文案。
struct PlaybackSegmentOption<T: Equatable>: Equatable {
    var value: T
    var label: String
}

func resolveSelectionIndex<T>(options: [PlaybackSegmentOption<T>], selectedValue: T) -> Int {
    if options.isEmpty { return 0 }
    let index = options.firstIndex { $0.value == selectedValue }
    return index ?? 0
}

func resolveSelectionLabel<T>(options: [PlaybackSegmentOption<T>], selectedValue: T, fallbackLabel: String) -> String {
    options.first { $0.value == selectedValue }?.label ?? fallbackLabel
}

func resolveEffectiveMobileQuality(rawMobileQuality: Int, isDataSaverActive: Bool, maxQualityWhenSaverActive: Int = 32) -> Int {
    isDataSaverActive ? min(rawMobileQuality, maxQualityWhenSaverActive) : rawMobileQuality
}

func resolveSegmentedSwipeTargetIndex(currentIndex: Int, totalDragPx: Float, optionCount: Int, thresholdPx: Float = 30) -> Int {
    if optionCount <= 0 { return 0 }
    let bounded = min(max(currentIndex, 0), optionCount - 1)
    if totalDragPx >= thresholdPx { return min(bounded + 1, optionCount - 1) }
    if totalDragPx <= -thresholdPx { return max(bounded - 1, 0) }
    return bounded
}

let DEFAULT_AUDIO_QUALITY_FOLLOW_LAST = 0

func resolveDefaultPlaybackQualityOptions() -> [PlaybackSegmentOption<Int>] {
    [
        PlaybackSegmentOption(value: 126, label: "杜比视界"),
        PlaybackSegmentOption(value: 125, label: "HDR"),
        PlaybackSegmentOption(value: 120, label: "4K"),
        PlaybackSegmentOption(value: 116, label: "1080P60"),
        PlaybackSegmentOption(value: 112, label: "1080P+"),
        PlaybackSegmentOption(value: 80, label: "1080P"),
        PlaybackSegmentOption(value: 64, label: "720P"),
        PlaybackSegmentOption(value: 32, label: "480P"),
        PlaybackSegmentOption(value: 16, label: "360P")
    ]
}

func resolveDefaultAudioQualityOptions(storedPreference: Int = DEFAULT_AUDIO_QUALITY_FOLLOW_LAST) -> [PlaybackSegmentOption<Int>] {
    let options = [
        PlaybackSegmentOption(value: DEFAULT_AUDIO_QUALITY_FOLLOW_LAST, label: "跟随上次"),
        PlaybackSegmentOption(value: 30251, label: "Hi-Res 无损"),
        PlaybackSegmentOption(value: 30250, label: "杜比全景声"),
        PlaybackSegmentOption(value: -1, label: "AAC")
    ]
    if storedPreference <= 0 || options.contains(where: { $0.value == storedPreference }) { return options }
    let label: String
    switch storedPreference {
    case 30216: label = "64K"
    case 30232: label = "132K"
    case 30280: label = "192K"
    case 30255: label = "杜比全景声 · 30255"
    default: label = String(storedPreference)
    }
    return options + [PlaybackSegmentOption(value: storedPreference, label: label)]
}

func normalizeDefaultAudioQualityOption(value: Int) -> Int {
    (value == DEFAULT_AUDIO_QUALITY_FOLLOW_LAST || value == -1 || value > 0) ? value : -1
}

func resolveDefaultQualitySubtitle(rawQuality: Int, fallbackSubtitle: String, isLoggedIn: Bool, isVip: Bool) -> String {
    if !isVip && isLoggedIn && rawQuality > 80 { return "非大会员将自动以 1080P 起播" }
    if !isLoggedIn && rawQuality > 64 { return "未登录时将自动以 720P 起播" }
    return fallbackSubtitle
}

func resolveFullscreenModeSegmentOptions() -> [PlaybackSegmentOption<String>] {
    [PlaybackSegmentOption(value: "AUTO", label: "自动"), PlaybackSegmentOption(value: "NONE", label: "不改"), PlaybackSegmentOption(value: "VERTICAL", label: "竖屏"), PlaybackSegmentOption(value: "HORIZONTAL", label: "横屏")]
}

func resolveFullscreenAspectRatioSegmentOptions() -> [PlaybackSegmentOption<String>] {
    [PlaybackSegmentOption(value: "FIT", label: "适应"), PlaybackSegmentOption(value: "FILL", label: "填充"), PlaybackSegmentOption(value: "RATIO_16_9", label: "16:9"), PlaybackSegmentOption(value: "RATIO_4_3", label: "4:3"), PlaybackSegmentOption(value: "STRETCH", label: "拉伸")]
}