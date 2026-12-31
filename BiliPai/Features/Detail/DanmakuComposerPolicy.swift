import Foundation

/// 上游 DanmakuComposerPolicy.kt 的 Swift 对照：弹幕发送颜色/选项/占位文案/输入栏与更多菜单展示判定。
let DANMAKU_SEND_VIP_GRADUAL_COLOR = -1
let DANMAKU_VIP_GRADUAL_START_COLOR: UInt32 = 0xFFF2509E
let DANMAKU_VIP_GRADUAL_END_COLOR: UInt32 = 0xFF308BCD
let DANMAKU_CONTROL_BAR_INLINE_INPUT_MIN_WIDTH_DP = 720
let DANMAKU_CONTROL_BAR_INPUT_CAPSULE_MIN_WIDTH_DP = 96
let DANMAKU_CONTROL_BAR_COMPACT_SEND_MAX_WIDTH_DP = 480

struct DanmakuSendOption<T: Equatable>: Equatable {
    let value: T
    let label: String
}

enum DanmakuComposerPolicy {
    static func resolveEffectiveDanmakuSendColor(requestedColor: Int, vipColorAvailable: Bool) -> Int {
        requestedColor == DANMAKU_SEND_VIP_GRADUAL_COLOR && !vipColorAvailable ? 0xFFFFFF : requestedColor
    }

    static func shouldUseInlineDanmakuComposer(isFullscreenMode: Bool) -> Bool { isFullscreenMode }

    static func shouldShowDanmakuInputInControlBar(isFullscreen: Bool, widthDp: Int) -> Bool {
        isFullscreen && widthDp >= DANMAKU_CONTROL_BAR_INLINE_INPUT_MIN_WIDTH_DP
    }

    static func shouldDrawDanmakuInputCapsule(availableWidthDp: Int) -> Bool {
        availableWidthDp >= DANMAKU_CONTROL_BAR_INPUT_CAPSULE_MIN_WIDTH_DP
    }

    static func shouldShowCompactDanmakuSendAction(isFullscreen: Bool, widthDp: Int) -> Bool {
        (isFullscreen && widthDp < DANMAKU_CONTROL_BAR_COMPACT_SEND_MAX_WIDTH_DP) || (!isFullscreen && widthDp >= 720)
    }

    static func shouldShowDanmakuSendInMoreActions(isFullscreen: Bool, showInlineDanmakuInput: Bool) -> Bool {
        isFullscreen && !showInlineDanmakuInput
    }

    static func resolveDanmakuInputPlaceholder(isLoggedIn: Bool) -> String {
        isLoggedIn ? "发个友善的弹幕见证当下" : "登录后发送弹幕"
    }

    static func resolveDanmakuComposerLoginBlockedMessage() -> String {
        "请先登录后再发送弹幕"
    }

    static func danmakuSendColorOptions() -> [DanmakuSendOption<Int>] {
        [DanmakuSendOption(value: 0xFFFFFF, label: "白色"), DanmakuSendOption(value: 0xFE0302, label: "红色"), DanmakuSendOption(value: 0xFF7204, label: "橙色"), DanmakuSendOption(value: 0xFFAA02, label: "金色"), DanmakuSendOption(value: 0xFFD302, label: "黄色"), DanmakuSendOption(value: 0xFFFF00, label: "亮黄"), DanmakuSendOption(value: 0xA0EE00, label: "黄绿"), DanmakuSendOption(value: 0x00CD00, label: "绿色"), DanmakuSendOption(value: 0x019899, label: "青色"), DanmakuSendOption(value: 0x4266BE, label: "蓝色"), DanmakuSendOption(value: 0x89D5FF, label: "天蓝"), DanmakuSendOption(value: 0xCC0273, label: "紫色"), DanmakuSendOption(value: 0x222222, label: "黑色"), DanmakuSendOption(value: 0x9B9B9B, label: "灰色")]
    }

    static func danmakuSendModeOptions() -> [DanmakuSendOption<Int>] {
        [DanmakuSendOption(value: 1, label: "滚动"), DanmakuSendOption(value: 5, label: "顶部"), DanmakuSendOption(value: 4, label: "底部")]
    }

    static func danmakuSendFontSizeOptions() -> [DanmakuSendOption<Int>] {
        [DanmakuSendOption(value: 18, label: "小"), DanmakuSendOption(value: 25, label: "标准")]
    }
}