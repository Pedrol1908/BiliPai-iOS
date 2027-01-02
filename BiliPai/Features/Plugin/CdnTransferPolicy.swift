import Foundation

/// 上游 CdnTransferPolicy.kt 的 Swift 对照：CDN 区间解析/分段/自适应切片/对冲判定与健康度衰减。
let CDN_TRANSFER_WINDOW_BYTES: Int64 = 1024 * 1024
let CDN_MIN_PARALLEL_BYTES: Int64 = 256 * 1024
let CDN_MAX_CONNECTIONS = 4
let CDN_ENHANCED_MAX_CONNECTIONS = 32
let CDN_HEAD_PROBE_BYTES: Int64 = 64 * 1024
let CDN_MIN_PIECE_BYTES: Int64 = 128 * 1024
let CDN_DEFAULT_PIECE_BYTES: Int64 = 256 * 1024
let CDN_MAX_PIECE_BYTES: Int64 = 512 * 1024

struct CdnContentRange: Equatable {
    let start: Int64
    let end: Int64
    let total: Int64
}

struct CdnByteRange: Equatable {
    let start: Int64
    let endInclusive: Int64
}

struct CdnCandidateHealth: Equatable {
    var firstFrameTimeoutCount: Int = 0
    var bufferingCount: Int = 0
    var playbackErrorCount: Int = 0
    var readyCount: Int = 0
    var manualProbeLatencyMs: Int64? = nil
    var manualProbeSpeedKbps: Double? = nil
    var healthWindowStartedAtMs: Int64 = 0
    var lastUpdatedAtMs: Int64 = 0
    var lastProbeAtMs: Int64 = 0
}

enum CdnTransferPolicy {
    private static func toIntSafe(_ value: Int64) -> Int {
        Int(min(value, Int64(Int32.max)))
    }

    static func parseCdnContentRange(_ value: String?) -> CdnContentRange? {
        let trimmed = (value ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let pattern = "^bytes (\\d+)-(\\d+)/(\\d+)$"
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else { return nil }
        let range = NSRange(location: 0, length: (trimmed as NSString).length)
        guard let match = regex.firstMatch(in: trimmed, range: range), match.numberOfRanges == 4,
              let r1 = Range(match.range(at: 1), in: trimmed), let r2 = Range(match.range(at: 2), in: trimmed), let r3 = Range(match.range(at: 3), in: trimmed),
              let first = Int64(trimmed[r1]), let last = Int64(trimmed[r2]), let size = Int64(trimmed[r3]) else { return nil }
        if first < 0 || last < first || size <= last { return nil }
        return CdnContentRange(start: first, end: last, total: size)
    }

    static func isExactCdnRange(status: Int, header: String?, range: CdnByteRange) -> Bool {
        guard let actual = parseCdnContentRange(header) else { return false }
        return status == 206 && actual.start == range.start && actual.end == range.endInclusive
    }

    static func splitCdnRange(start: Int64, length: Int64, connections: Int) -> [CdnByteRange] {
        if start < 0 || length <= 0 || length - 1 > Int64.max - start { return [] }
        let count = min(max(connections, 1), min(CDN_MAX_CONNECTIONS, toIntSafe(length)))
        let chunk = length / Int64(count)
        return (0..<count).map { index in
            let first = start + Int64(index) * chunk
            let end = index == count - 1 ? start + length - 1 : first + chunk - 1
            return CdnByteRange(start: first, endInclusive: end)
        }
    }

    static func resolveCdnConnections(bufferMs: Int64, speedBps: Int64, bitrateBps: Int64, limited: Bool) -> Int {
        if limited { return 1 }
        if bufferMs >= 30_000 { return 1 }
        if bufferMs < 5_000 || (bitrateBps > 0 && speedBps * 8 < bitrateBps) { return 3 }
        return 2
    }

    static func splitAdaptiveCdnPieces(start: Int64, length: Int64, targetConnections: Int, maxConnections: Int = CDN_ENHANCED_MAX_CONNECTIONS, startupBoundaryBytes: Int64 = 0) -> [CdnByteRange] {
        if start < 0 || length <= 0 || length - 1 > Int64.max - start { return [] }
        let segments: [(Int64, Int64)]
        if startupBoundaryBytes >= 1 && startupBoundaryBytes < length {
            segments = [(start, startupBoundaryBytes), (start + startupBoundaryBytes, length - startupBoundaryBytes)]
        } else {
            segments = [(start, length)]
        }
        let desiredCount = min(max(targetConnections, 1), min(max(maxConnections, 1), CDN_ENHANCED_MAX_CONNECTIONS))
        var result: [CdnByteRange] = []
        for (segStart, segLen) in segments {
            if desiredCount <= 1 {
                var offset: Int64 = 0
                while offset < segLen {
                    let chunk = min(CDN_TRANSFER_WINDOW_BYTES, segLen - offset)
                    result.append(CdnByteRange(start: segStart + offset, endInclusive: segStart + offset + chunk - 1))
                    offset += chunk
                }
            } else {
                let minPieces = max(toIntSafe((segLen + CDN_MAX_PIECE_BYTES - 1) / CDN_MAX_PIECE_BYTES), 1)
                let maxPieces = max(toIntSafe(segLen / CDN_MIN_PIECE_BYTES), 1)
                let pieceCount = max(1, min(min(max(desiredCount, minPieces), maxPieces), toIntSafe(segLen)))
                let chunk = segLen / Int64(pieceCount)
                for index in 0..<pieceCount {
                    let first = segStart + Int64(index) * chunk
                    let end = index == pieceCount - 1 ? segStart + segLen - 1 : first + chunk - 1
                    result.append(CdnByteRange(start: first, endInclusive: end))
                }
            }
        }
        return result
    }

    static func shouldHedgePiece(elapsedMs: Int64, sinceLastProgressMs: Int64, receivedBytes: Int, pieceLength: Int, bufferMs: Int64, sessionConnectionBps: Int64, alternateHostBps: Int64, medianFirstByteMs: Int64 = 0) -> Bool {
        if pieceLength <= 0 || receivedBytes >= pieceLength { return false }
        let stallThresholdMs = max(900, min(medianFirstByteMs * 3, 2400))
        if sinceLastProgressMs >= stallThresholdMs { return true }
        let minElapsedMs = max(1200, min(medianFirstByteMs * 4, 3000))
        if bufferMs >= 15_000 || elapsedMs < minElapsedMs { return false }
        let currentRateBps = Int64(receivedBytes) * 1000 / max(elapsedMs, 1)
        if alternateHostBps > 0 && alternateHostBps * 10 > currentRateBps * 15 { return true }
        if sessionConnectionBps > 0 && currentRateBps * 10 < sessionConnectionBps * 6 { return true }
        return false
    }

    static func decayCdnHealth(_ health: CdnCandidateHealth, nowMs: Int64) -> CdnCandidateHealth {
        let baseline: Int64
        if health.healthWindowStartedAtMs > 0 { baseline = health.healthWindowStartedAtMs }
        else if health.lastUpdatedAtMs > 0 { baseline = health.lastUpdatedAtMs }
        else { baseline = nowMs }
        let periods = Int(min(max(nowMs - baseline, 0) / (30 * 60_000), 16))
        let staleProbe = health.lastProbeAtMs > 0 && nowMs - health.lastProbeAtMs > 2 * 60_000
        var updated = health
        updated.firstFrameTimeoutCount = health.firstFrameTimeoutCount >> periods
        updated.bufferingCount = health.bufferingCount >> periods
        updated.playbackErrorCount = health.playbackErrorCount >> periods
        updated.readyCount = health.readyCount >> periods
        updated.manualProbeLatencyMs = staleProbe ? nil : health.manualProbeLatencyMs
        updated.manualProbeSpeedKbps = staleProbe ? nil : health.manualProbeSpeedKbps
        updated.healthWindowStartedAtMs = periods > 0 ? nowMs : baseline
        return updated
    }
}