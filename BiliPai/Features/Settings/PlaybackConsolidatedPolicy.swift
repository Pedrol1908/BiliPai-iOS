import Foundation

/// 上游 PlaybackConsolidatedPolicy.kt 的 Swift 对照：离开播放行为、双指调速、视频笔记显示、显示缩放与底栏滚动模式的合并语义与解析。
enum MiniPlayerMode: Equatable { case off, inAppOnly, systemPip, inAppAndSystemPip; var supportsSystemPip: Bool { self == .systemPip || self == .inAppAndSystemPip } }
enum BottomBarVisibilityMode: Equatable { case alwaysVisible, scrollHide, alwaysHidden }
enum AppUiScalePreset: Equatable { case compact, standard, comfortable, large }

enum PlaybackExitBehavior: Equatable {
    case stop, backgroundAudio, inAppMini, systemPip, inAppAndPip

    var label: String {
        switch self { case .stop: return "停止播放"; case .backgroundAudio: return "后台音频播放"; case .inAppMini: return "应用内小窗"; case .systemPip: return "系统画中画"; case .inAppAndPip: return "小窗和画中画" }
    }
    var description: String {
        switch self {
        case .stop: return "离开播放页或切到后台时立即停止播放"
        case .backgroundAudio: return "离开播放页或锁屏后继续在后台播放声音"
        case .inAppMini: return "返回应用内其他页面时收起为悬浮小窗继续播放"
        case .systemPip: return "切到桌面或其他应用时自动进入系统画中画"
        case .inAppAndPip: return "应用内使用悬浮小窗，切到桌面时进入系统画中画"
        }
    }
    var stopPlaybackOnExit: Bool { self == .stop }
    var backgroundPlaybackEnabled: Bool { self != .stop }
    var miniPlayerMode: MiniPlayerMode {
        switch self { case .stop, .backgroundAudio: return .off; case .inAppMini: return .inAppOnly; case .systemPip: return .systemPip; case .inAppAndPip: return .inAppAndSystemPip }
    }
    var supportsSystemPip: Bool { miniPlayerMode.supportsSystemPip }
}

func resolvePlaybackExitBehavior(stopPlaybackOnExit: Bool, backgroundPlaybackEnabled: Bool, miniPlayerMode: MiniPlayerMode) -> PlaybackExitBehavior {
    if stopPlaybackOnExit || !backgroundPlaybackEnabled { return .stop }
    switch miniPlayerMode {
    case .off: return .backgroundAudio
    case .inAppOnly: return .inAppMini
    case .systemPip: return .systemPip
    case .inAppAndSystemPip: return .inAppAndPip
    }
}

extension TwoFingerSpeedGestureMode {
    var label: String {
        switch self { case .off: return "关闭"; case .vertical: return "双指上下滑动"; case .horizontal: return "双指左右滑动" }
    }
    var description: String {
        switch self {
        case .off: return "不使用双指滑动调整播放倍速"
        case .vertical: return "双指在画面上下滑动时快速调整播放倍速"
        case .horizontal: return "双指在画面左右滑动时快速调整播放倍速"
        }
    }
    var verticalEnabled: Bool { self == .vertical }
    var horizontalEnabled: Bool { self == .horizontal }
}

func resolveTwoFingerSpeedGestureMode(verticalEnabled: Bool, horizontalEnabled: Bool) -> TwoFingerSpeedGestureMode {
    if verticalEnabled { return .vertical }
    if horizontalEnabled { return .horizontal }
    return .off
}

enum VideoNoteDisplayMode: Equatable {
    case off, collapsed, expanded

    var label: String { switch self { case .off: return "关闭"; case .collapsed: return "默认折叠"; case .expanded: return "默认展开" } }
    var description: String {
        switch self {
        case .off: return "在视频详情页隐藏视频笔记"
        case .collapsed: return "显示视频笔记入口，需要时手动展开查看"
        case .expanded: return "进入视频详情页时直接展开视频笔记内容"
        }
    }
    var noteEnabled: Bool { self != .off }
    var defaultCollapsed: Bool { self != .expanded }
}

func resolveVideoNoteDisplayMode(noteEnabled: Bool, defaultCollapsed: Bool) -> VideoNoteDisplayMode {
    if !noteEnabled { return .off }
    return defaultCollapsed ? .collapsed : .expanded
}

enum UnifiedDisplayScaleOption: Equatable {
    case percent90, percent95, standard, percent105, percent110, percent115

    var label: String {
        switch self {
        case .percent90: return "90%（紧凑）"
        case .percent95: return "95%（偏紧凑）"
        case .standard: return "100%（标准）"
        case .percent105: return "105%（舒适）"
        case .percent110: return "110%（偏大）"
        case .percent115: return "115%（大）"
        }
    }
    var densityMultiplier: Float {
        switch self { case .percent90: return 0.90; case .percent95: return 0.95; case .standard: return 1.00; case .percent105: return 1.05; case .percent110: return 1.10; case .percent115: return 1.15 }
    }
    var dpiOverridePercent: Int {
        switch self { case .percent90: return 90; case .percent95: return 95; case .standard: return 0; case .percent105: return 105; case .percent110: return 110; case .percent115: return 115 }
    }
    var uiScalePreset: AppUiScalePreset {
        switch self { case .percent90, .percent95: return .compact; case .standard: return .standard; case .percent105: return .comfortable; case .percent110, .percent115: return .large }
    }
}

func resolveUnifiedDisplayScaleOption(uiScalePreset: AppUiScalePreset, dpiOverridePercent: Int) -> UnifiedDisplayScaleOption {
    if dpiOverridePercent > 0 {
        let all: [UnifiedDisplayScaleOption] = [.percent90, .percent95, .standard, .percent105, .percent110, .percent115]
        return all.min { a, b in
            let ta = a.dpiOverridePercent == 0 ? 100 : a.dpiOverridePercent
            let tb = b.dpiOverridePercent == 0 ? 100 : b.dpiOverridePercent
            return abs(ta - dpiOverridePercent) < abs(tb - dpiOverridePercent)
        } ?? .standard
    }
    switch uiScalePreset {
    case .compact: return .percent90
    case .standard: return .standard
    case .comfortable: return .percent105
    case .large: return .percent115
    }
}

enum BottomBarScrollDisplayMode: Equatable {
    case alwaysExpanded, scrollCompact, scrollHide, alwaysHide

    var label: String { switch self { case .alwaysExpanded: return "始终展开"; case .scrollCompact: return "滚动时收缩合并"; case .scrollHide: return "滚动时隐藏"; case .alwaysHide: return "始终隐藏" } }
    var description: String {
        switch self {
        case .alwaysExpanded: return "底栏始终完整显示，滚动时不收缩也不隐藏"
        case .scrollCompact: return "向下浏览时收起底栏并合并附属控件，上滑或点击展开"
        case .scrollHide: return "向下浏览时自动隐藏底栏，向上滑动时恢复显示"
        case .alwaysHide: return "隐藏底栏以获得更大浏览视野"
        }
    }
    var visibilityMode: BottomBarVisibilityMode {
        switch self { case .alwaysExpanded, .scrollCompact: return .alwaysVisible; case .scrollHide: return .scrollHide; case .alwaysHide: return .alwaysHidden }
    }
    var scrollCompactEnabled: Bool { self == .scrollCompact }
    var linkedDockMergeEnabled: Bool { self == .scrollCompact }
}

func resolveBottomBarScrollDisplayMode(visibilityMode: BottomBarVisibilityMode, scrollCompactEnabled: Bool, linkedDockMergeEnabled: Bool) -> BottomBarScrollDisplayMode {
    switch visibilityMode {
    case .scrollHide: return .scrollHide
    case .alwaysHidden: return .alwaysHide
    case .alwaysVisible: return (scrollCompactEnabled || linkedDockMergeEnabled) ? .scrollCompact : .alwaysExpanded
    }
}