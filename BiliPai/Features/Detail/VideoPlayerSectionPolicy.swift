import Foundation

/// 上游 video/ui/section/VideoPlayerSection.kt 的 Swift 对照：播放器分区主体（VideoPlayerSection(state, actions, modifier)；环境光呈现优先取 LocalAmbientPresentation，否则按 player 记忆 AmbientPresentation；控制器同理取 LocalAmbientController 或 AmbientFrameController；播放恢复最新值的采用条件为 bvid 相同、当前 cid 未定或与恢复 cid 相同、账号作用域与 videoPlaybackAccountScope 一致；复制播放诊断报告含 bvid/cid/画质/播放地址/音频地址/刷新错误并提示 播放诊断已复制；注入 LocalPlayerFeedbackCapture(PlayerPageBackdropCapture)、环境光呈现与控制器、LocalPlaybackRecoveryUpdate、LocalCopyPlaybackRecoveryReport，主题 token 的 liquidGlassEnabled 取 playerGlassEnabled；非全屏且无宿主环境光时绘制 PlayerAmbientGlow；内容由 VideoPlayerSectionContent 承载；长按倍速手势启动条件为未锁屏且非多指；起始决策 resolveLongPressSpeedStartDecision 依据当前播放参数、上次原始参数、锁定态、请求倍速与当前音质，给出原始参数、是否清除既有锁定与目标参数，记录手势起始锁定态并在需要时清除锁定）；组件包括覆盖层宿主、字幕宿主、跳播提示、下一集与抽屉覆盖、弹幕池宿主、缩放控制器、明信片截图动作、分区手势修饰、输出与封面舞台、弹幕运行时、返回与 Snackbar chrome、Anime4K 运行时、键盘修饰键、根共享元素结果、揭示与表面状态、封面与揭示宿主、手动开始状态、长按倍速启动/解锁/结束、封面呈现、互动反馈覆盖层、首次全屏手势提示、弹幕覆盖层、启动状态、PlayerAutoFullscreenEffect、帧捕获宿主、拖拽手势状态、全屏滑动切换剧集上下文与提示、长按手势状态(初始倍速)、拖拽/长按倍速/点按/抽屉手势修饰、输出绑定与帧效果、playerOutputViewport、VideoPlayerNativeOutput、前台生命周期、弹幕加载、启动 chrome、长按倍速反馈、手势反馈与等级反馈、滑到全屏反馈、续播与跳转反馈、入口帧上报、封面绘制上报与封面层。
let VIDEO_PLAYER_SECTION_MAIN_SPEC_FEEDBACK_CODE_LOCKED = "locked"

struct VideoPlayerSectionMainSpecRecoveryFilterInput: Equatable {
    let stateBvid: String
    let requestCid: Int64
    let currentCid: Int64
    let recoveryBvid: String
    let recoveryCid: Int64
    let recoveryAccountScope: String
    let currentAccountScope: String
}

struct VideoPlayerSectionMainSpecStartDecision: Equatable {
    let originalPlaybackParameters: String
    let targetPlaybackParameters: String
    let clearExistingLock: Bool
}

func shouldAcceptVideoPlayerSectionMainSpecRecovery(input: VideoPlayerSectionMainSpecRecoveryFilterInput) -> Bool {
    guard input.recoveryBvid == input.stateBvid else { return false }
    guard input.currentCid <= 0 || input.currentCid == input.recoveryCid else { return false }
    return input.recoveryAccountScope == input.currentAccountScope
}

func shouldEnableVideoPlayerSectionMainSpecLongPressSpeedGesture(isScreenLocked: Bool, isMultiTouchActive: Bool) -> Bool {
    !isScreenLocked && !isMultiTouchActive
}

func resolveVideoPlayerSectionMainSpecLongPressSpeedStartDecision(currentPlaybackParametersSpeed: Float, previousOriginalSpeed: Float?, longPressSpeedLocked: Bool, requestedSpeed: Float, currentAudioQuality: Int) -> VideoPlayerSectionMainSpecStartDecision {
    let original = longPressSpeedLocked ? (previousOriginalSpeed ?? currentPlaybackParametersSpeed) : currentPlaybackParametersSpeed
    let clearLock = longPressSpeedLocked && abs(requestedSpeed - 1.0) > 0.001
    let target = clearLock ? 1.0 : max(0.25, min(requestedSpeed, 3.0))
    return VideoPlayerSectionMainSpecStartDecision(originalPlaybackParameters: "speed=" + String(original), targetPlaybackParameters: "speed=" + String(target) + "&aq=" + String(currentAudioQuality), clearExistingLock: clearLock)
}

func resolveVideoPlayerSectionMainSpecCopyReportLabel(errorMessage: String?) -> String {
    let suffix = errorMessage.map { " refreshError=" + $0 } ?? ""
    return "播放诊断" + suffix
}

func shouldShowVideoPlayerSectionMainSpecAmbientGlow(isFullscreen: Bool, hasHostedAmbient: Bool) -> Bool {
    !isFullscreen && !hasHostedAmbient
}

func resolveVideoPlayerSectionMainSpecEffectiveLiquidGlass(playerGlassEnabled: Bool) -> Bool {
    playerGlassEnabled
}

func resolveVideoPlayerSectionMainSpecGestureFeedbackCode(isLocked: Bool, isMultiTouch: Bool) -> String? {
    if isLocked { return VIDEO_PLAYER_SECTION_MAIN_SPEC_FEEDBACK_CODE_LOCKED }
    if isMultiTouch { return "multiTouch" }
    return nil
}

func shouldRunVideoPlayerSectionMainSpecTapGestures(controlsVisible: Bool, isLocked: Bool) -> Bool {
    controlsVisible || isLocked
}

func shouldShowVideoPlayerSectionMainSpecStartupStatus(isLoading: Bool, hasError: Bool) -> Bool {
    isLoading || hasError
}

func resolveVideoPlayerSectionMainSpecZoomScale(currentScale: Float, pinchDelta: Float) -> Float {
    let target = currentScale + pinchDelta
    return min(max(target, 1.0), 2.5)
}