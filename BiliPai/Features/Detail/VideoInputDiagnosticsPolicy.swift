import Foundation

/// 上游 video/screen/VideoInputDiagnostics.kt 的 Swift 对照：输入诊断日志（只观察不消费；层挂载/卸载摘要；尺寸日志最多每 250ms 一条；全屏形变不刷屏）。
let VIDEO_INPUT_SIZE_LOG_THROTTLE_MS: Int64 = 250

func resolveVideoInputLayerSummary(layer: String, snapshot: String) -> String {
    "layer=\(layer) \(snapshot)"
}

func shouldEmitVideoInputSizeLog(verboseLogsEnabled: Bool, lastLogAtMillis: Int64, nowMillis: Int64) -> Bool {
    guard verboseLogsEnabled else { return false }
    if lastLogAtMillis != 0 && nowMillis - lastLogAtMillis < VIDEO_INPUT_SIZE_LOG_THROTTLE_MS { return false }
    return true
}

func shouldConsumePointerInputForVideoInputDiagnostics() -> Bool { false }
func shouldMatchVideoInputGestureIdsAcrossLayers() -> Bool { true }