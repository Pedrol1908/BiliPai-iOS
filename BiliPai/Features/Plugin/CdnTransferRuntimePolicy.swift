import Foundation

/// 上游 plugin/CdnTransferRuntime.kt 的 Swift 对照：CDN 传输运行时快照（节点活跃/字节/速度/首字节/完成/失败/冷却/封禁、回退/续传/救援计数与 23 项快照字段聚合）。
struct CdnNodeTransferSpec: Equatable {
    var host: String
    var active: Int = 0
    var bytes: Int64 = 0
    var speedBps: Int64 = 0
    var firstByteMs: Int64? = nil
    var completed: Int = 0
    var failures: Int = 0
    var cooldownUntilMs: Int64 = 0
    var updatedAtMs: Int64 = 0
    var lastStatus: Int? = nil
    var measuredAtMs: Int64 = 0
    var banned: Bool = false
}

struct CdnTransferRuntimeSnapshotSpec: Equatable {
    var nodeCount: Int
    var activeNodeCount: Int
    var bannedHostCount: Int
    var cooledDownHostCount: Int
    var preferredHost: String?
    var networkBytes: Int64
    var deliveredBytes: Int64
    var fallbackCount: Int
    var resumedCount: Int
    var rescueCount: Int
    var bufferMs: Int64
    var connections: Int
    var parallelEnabled: Bool
    var accelerationMode: String
    var mirrorMode: String
    var concurrencyPreset: String
    var allowCellular: Bool
}

func resolveCdnTransferRuntimeSnapshotSpec(nodes: [CdnNodeTransferSpec], preferredHost: String?, networkBytes: Int64, deliveredBytes: Int64, fallbackCount: Int, resumedCount: Int, rescueCount: Int, bufferMs: Int64, connections: Int, parallelEnabled: Bool, accelerationMode: String, mirrorMode: String, concurrencyPreset: String, allowCellular: Bool, updatedAtMs: Int64) -> CdnTransferRuntimeSnapshotSpec {
    let banned = nodes.filter { $0.banned }.count
    let cooling = nodes.filter { $0.cooldownUntilMs > updatedAtMs }.count
    return CdnTransferRuntimeSnapshotSpec(nodeCount: nodes.count, activeNodeCount: nodes.filter { $0.active > 0 }.count, bannedHostCount: banned, cooledDownHostCount: cooling, preferredHost: preferredHost.flatMap { $0.isEmpty ? nil : $0 }, networkBytes: max(networkBytes, 0), deliveredBytes: max(deliveredBytes, 0), fallbackCount: max(fallbackCount, 0), resumedCount: max(resumedCount, 0), rescueCount: max(rescueCount, 0), bufferMs: max(bufferMs, 0), connections: max(connections, 1), parallelEnabled: parallelEnabled, accelerationMode: accelerationMode, mirrorMode: mirrorMode, concurrencyPreset: concurrencyPreset, allowCellular: allowCellular)
}

func cdnDeliveredRatio(networkBytes: Int64, deliveredBytes: Int64) -> Float {
    guard networkBytes > 0 else { return 0 }
    return Float(min(max(Double(deliveredBytes) / Double(networkBytes), 0), 1))
}