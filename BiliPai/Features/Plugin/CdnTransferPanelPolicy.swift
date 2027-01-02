import Foundation

/// 上游 plugin/CdnTransferPanel.kt 的 Swift 对照：CDN 加速面板（节点活跃/缓冲/吞吐聚合、30 秒缓冲进度、速度与字节格式化、节点排序与冷却禁用）。
func formatCdnSpeedMbps(_ bytesPerSecond: Int64) -> String {
    String(format: "%.1f Mbps", Double(max(bytesPerSecond, 0)) * 8.0 / 1_000_000.0)
}

func formatCdnBytesMiB(_ bytes: Int64) -> String {
    String(format: "%.1f MiB", Double(max(bytes, 0)) / 1_048_576.0)
}

struct CdnTransferPanelSpec: Equatable {
    var activeNodes: Int
    var bufferProgress: Float
    var bufferSeconds: Int64
    var deliveredLabel: String
    var isStreaming: Bool
    var canToggleAccelerationMode: Bool
    var hasTemporarilyDisabledNodes: Bool
    var highestSpeedBps: Int64
}

func resolveCdnTransferPanelSpec(activeNodes: Int, bufferMs: Int64, speedHistory: [Int64], deliveredBytes: Int64, checking: Bool, experimentalRewriteEnabled: Bool, hasDisabledNode: Bool) -> CdnTransferPanelSpec {
    let active = max(activeNodes, 0)
    let buffer = max(bufferMs, 0)
    let highest = speedHistory.max() ?? 0
    return CdnTransferPanelSpec(activeNodes: active, bufferProgress: Float(min(max(Double(buffer) / 30000.0, 0), 1)), bufferSeconds: buffer / 1000, deliveredLabel: formatCdnBytesMiB(deliveredBytes), isStreaming: !checking && active > 0, canToggleAccelerationMode: !experimentalRewriteEnabled, hasTemporarilyDisabledNodes: hasDisabledNode, highestSpeedBps: highest)
}

func resolveCdnNodeDisplaySpeedKbps(speedKbps: Int64?) -> Int64 {
    max((speedKbps ?? 0) * 125, 0)
}