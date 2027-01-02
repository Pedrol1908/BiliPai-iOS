import Foundation

/// 上游 video/ui/overlay/LiveDanmakuOverlay.kt 的 Swift 对照：直播弹幕渲染覆盖层（批处理间隔 100ms；方括号表情标记正则 \[(.*?)\]；历史窗口 20_000ms；活跃弹幕上限 160、待处理上限 80、启动前待处理阈值 48；按 sessionKey 与是否独立 Surface 重建；显示区域安全钳制，默认 1f；接收 danmakuFlow、active、interactionEnabled、捕获就绪回调、用户点击/举报回调、isFullscreen、亮度因子、视频 SurfaceView、目标帧率回调；被动覆盖模式禁用原生触摸并从 Compose 捕获命中锚点；弹幕构造复用字号/描边/行数/滚动与固定时长解析及屏蔽规则）。
let LIVE_DANMAKU_BATCH_INTERVAL_MS: Int64 = 100
let LIVE_DANMAKU_HISTORY_MS: Int64 = 20000
let LIVE_DANMAKU_MAX_ACTIVE = 160
let LIVE_DANMAKU_MAX_PENDING = 80
let LIVE_DANMAKU_PENDING_BEFORE_START = 48

func resolveLiveDanmakuSafeDisplayAreaSpec(_ displayArea: Float) -> Float {
    min(max(displayArea, 0), 1)
}

func shouldFlushLiveDanmakuBatchSpec(pendingCount: Int, elapsedMs: Int64) -> Bool {
    pendingCount > 0 && elapsedMs >= LIVE_DANMAKU_BATCH_INTERVAL_MS
}

func shouldStartLiveDanmakuBeforeActiveSpec(pendingCount: Int) -> Bool {
    pendingCount >= LIVE_DANMAKU_PENDING_BEFORE_START
}

func shouldDropPendingLiveDanmakuSpec(pendingCount: Int) -> Bool {
    pendingCount >= LIVE_DANMAKU_MAX_PENDING
}

func shouldEvictLiveDanmakuHistorySpec(itemAgeMs: Int64) -> Bool {
    itemAgeMs > LIVE_DANMAKU_HISTORY_MS
}

func resolveLiveDanmakuCapacitySpec(activeCount: Int) -> Int {
    max(LIVE_DANMAKU_MAX_ACTIVE - max(activeCount, 0), 0)
}

func resolveLiveDanmakuSessionKeySpec(sessionKey: String, useIndependentSurface: Bool) -> String {
    sessionKey + (useIndependentSurface ? "|surface" : "|view")
}

func shouldRenderLiveDanmakuSpec(active: Bool, surfaceVisible: Bool) -> Bool {
    active && surfaceVisible
}

func shouldEnableLiveDanmakuInteractionSpec(interactionEnabled: Bool, isFullscreen: Bool) -> Bool {
    interactionEnabled && isFullscreen
}

func resolveLiveDanmakuEmoteTagsSpec(_ text: String) -> [String] {
    guard let regex = try? NSRegularExpression(pattern: "\\[(.*?)\\]") else { return [] }
    let ns = text as NSString
    return regex.matches(in: text, range: NSRange(location: 0, length: ns.length)).map { ns.substring(with: $0.range(at: 1)) }
}

func shouldShowLiveDanmakuByTypeSpec(showStandard: Bool) -> Bool {
    showStandard
}

func resolveLiveDanmakuBrightnessFactorSpec(_ factor: Float) -> Float {
    min(max(factor, 0), 1)
}

func shouldUseLiveDanmakuIndependentSurfaceSpec(useIndependentSurface: Bool) -> Bool {
    useIndependentSurface
}

func resolveLiveDanmakuTargetFrameRateSpec(_ hz: Float) -> Float {
    max(hz, 0)
}

func shouldClearLiveDanmakuTimelineSpec(sessionKeyChanged: Bool) -> Bool {
    sessionKeyChanged
}

func resolveLiveDanmakuDisplayAreaHeightFractionSpec(_ safeArea: Float) -> Float {
    min(max(safeArea, 0), 1)
}

func resolveLiveDanmakuPendingQueueLimitSpec(activeCount: Int) -> Int {
    max(LIVE_DANMAKU_MAX_PENDING - max(activeCount, 0) / 2, 0)
}

func shouldQueueLiveDanmakuWhileInactiveSpec(active: Bool, pendingCount: Int) -> Bool {
    !active && pendingCount < LIVE_DANMAKU_PENDING_BEFORE_START
}

func resolveLiveDanmakuAnchorClampSpec(x: Float, y: Float) -> (x: Float, y: Float) {
    (min(max(x, 0), 1), min(max(y, 0), 1))
}

func shouldReportLiveDanmakuSpec(hasReportHandler: Bool) -> Bool {
    hasReportHandler
}

func shouldInvokeLiveDanmakuCaptureReadySpec(interactionEnabled: Bool) -> Bool {
    interactionEnabled
}

func resolveLiveDanmakuPendingOverflowDropSpec(pendingCount: Int) -> Bool {
    pendingCount > LIVE_DANMAKU_MAX_PENDING
}

func resolveLiveDanmakuScrollDurationFallbackSpec(baseMs: Int64) -> Int64 {
    max(baseMs, 0)
}