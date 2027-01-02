import Foundation

/// 上游 CdnAutoConcurrencyController.kt 的 Swift 对照：CDN 并发线程阶梯自适应（起播加速、首包慢/低缓冲爬坡、吞吐试验回退与 412/429 限流保护）。
let CDN_AUTO_CONCURRENCY_LADDER = [4, 6, 8, 12, 16, 24, 32]
let CDN_AUTO_CONCURRENCY_ENHANCED_MAX_CONNECTIONS = 32

final class CdnAutoConcurrencyController {
    private struct Bucket { let atMs: Int64; var bytes: Int64 }
    private struct Rest { let untilMs: Int64; let hard: Bool }
    private struct Trial { let fromLevel: Int; let baselineBps: Int64; let checkAtMs: Int64 }

    private let nowMs: () -> Int64
    private let lock = NSRecursiveLock()
    private var level: Int = 2
    private var changedAtMs: Int64 = 0
    private var startupBaseLevel: Int? = nil
    private var startupUntilMs: Int64 = 0
    private var trial: Trial? = nil
    private var resting: [Int: Rest] = [:]
    private var buckets: [Bucket] = []
    private var lastReason: String = "稳态"

    private let defaultBaseLevel = 2
    private let startupLevelMed = 3
    private let startupLevelHigh = 4
    private let startupComfortBufferMs: Int64 = 15_000
    private let startupMaxMs: Int64 = 25_000
    private let stepCooldownMs: Int64 = 2_500
    private let trialMs: Int64 = 10_000
    private let windowMs: Int64 = 5_000
    private let bucketMs: Int64 = 250
    private let softRestMs: Int64 = 90_000
    private let pushbackRestMs: Int64 = 180_000
    private let lowBufferMs: Int64 = 6_000
    private let highBufferMs: Int64 = 30_000
    private let slowFirstByteMs: Int64 = 1_500

    init(nowMs: @escaping () -> Int64 = { Int64(Date().timeIntervalSince1970 * 1000) }) {
        self.nowMs = nowMs
    }

    func onNewSession(maxCap: Int) {
        lock.lock(); defer { lock.unlock() }
        let now = nowMs()
        let maxIdx = maxLadderIndex(maxCap)
        let targetStartup = min(maxIdx, maxCap >= 16 ? startupLevelHigh : startupLevelMed)
        if level < targetStartup {
            startupBaseLevel = level
            level = targetStartup
            changedAtMs = now
            startupUntilMs = now + startupMaxMs
            trial = nil
            lastReason = "起播加速"
        } else {
            startupBaseLevel = nil
            startupUntilMs = 0
        }
    }

    func onBytesDelivered(_ bytes: Int) {
        lock.lock(); defer { lock.unlock() }
        if bytes <= 0 { return }
        let now = nowMs()
        pruneBuckets(now)
        if let last = buckets.last, now - last.atMs < bucketMs {
            buckets[buckets.count - 1].bytes += Int64(bytes)
        } else {
            buckets.append(Bucket(atMs: now, bytes: Int64(bytes)))
        }
    }

    func onFirstByteSlow(firstByteMs: Int64, saturated: Bool, maxCap: Int) {
        lock.lock(); defer { lock.unlock() }
        if !saturated || firstByteMs < slowFirstByteMs { return }
        maybeStepUp(now: nowMs(), maxCap: maxCap, reason: "首包较慢")
    }

    func onPlaybackSample(bufferMs: Int64, bitrateBps: Int64, saturated: Bool, maxCap: Int) {
        lock.lock(); defer { lock.unlock() }
        let now = nowMs()
        let maxIdx = maxLadderIndex(maxCap)
        if level > maxIdx { level = maxIdx; trial = nil }
        if let base = startupBaseLevel, bufferMs >= startupComfortBufferMs || now >= startupUntilMs {
            startupBaseLevel = nil
            startupUntilMs = 0
            if level > base && trial == nil {
                level = min(base, maxIdx)
                changedAtMs = now
                lastReason = "起播结束"
            }
        }
        if let currentTrial = trial, now >= currentTrial.checkAtMs {
            let currentBps = windowThroughputBps(now)
            trial = nil
            if currentTrial.baselineBps > 0 && currentBps * 100 < currentTrial.baselineBps * 112 {
                resting[level] = Rest(untilMs: now + softRestMs, hard: false)
                level = min(currentTrial.fromLevel, maxIdx)
                changedAtMs = now
                lastReason = "增益不足回退"
            } else {
                lastReason = "稳态"
            }
            return
        }
        let bps = windowThroughputBps(now)
        let underBitrate = bitrateBps > 0 && bps > 0 && bps * 8 < bitrateBps && saturated
        if bufferMs < lowBufferMs || underBitrate {
            maybeStepUp(now: now, maxCap: maxCap, reason: bufferMs < lowBufferMs ? "低缓冲爬坡" : "带宽不足爬坡")
        }
    }

    func onPushback(status: Int) {
        lock.lock(); defer { lock.unlock() }
        if status != 412 && status != 429 { return }
        let now = nowMs()
        startupBaseLevel = nil
        startupUntilMs = 0
        trial = nil
        resting[level] = Rest(untilMs: now + pushbackRestMs, hard: true)
        let nextLevel = max(level - 2, 0)
        if nextLevel != level { level = nextLevel; changedAtMs = now }
        lastReason = "限流回退"
    }

    func resolveTargetConnections(bufferMs: Int64, bitrateBps: Int64, maxCap: Int, isAuto: Bool) -> (Int, String) {
        lock.lock(); defer { lock.unlock() }
        let now = nowMs()
        let clampedCap = min(max(maxCap, 1), CDN_AUTO_CONCURRENCY_ENHANCED_MAX_CONNECTIONS)
        let hardCapIdx = hardCapIndex(now)
        let hardCapThreads = min(CDN_AUTO_CONCURRENCY_LADDER[hardCapIdx], clampedCap)
        if !isAuto {
            let fixed: Int
            if isInHardPushback(now) { fixed = 1 }
            else if bufferMs >= highBufferMs { fixed = min(clampedCap, 2) }
            else { fixed = clampedCap }
            let reason: String
            if isInHardPushback(now) { reason = "限流保护" }
            else if bufferMs >= highBufferMs { reason = "缓冲充足" }
            else { reason = "固定线程" }
            return (fixed, reason)
        }
        let currentThreads = min(CDN_AUTO_CONCURRENCY_LADDER[min(max(level, 0), maxLadderIndex(clampedCap))], hardCapThreads)
        let effective: Int
        if isInHardPushback(now) { effective = min(currentThreads, 2) }
        else if bufferMs >= highBufferMs && startupBaseLevel == nil { effective = min(currentThreads, 4) }
        else { effective = currentThreads }
        let reason: String
        if isInHardPushback(now) { reason = "限流回退" }
        else if bufferMs >= highBufferMs && startupBaseLevel == nil { reason = "缓冲充足" }
        else { reason = lastReason }
        return (max(effective, 1), reason)
    }

    func currentWindowThroughputBps() -> Int64 {
        lock.lock(); defer { lock.unlock() }
        return windowThroughputBps(nowMs())
    }

    func reset() {
        lock.lock(); defer { lock.unlock() }
        level = defaultBaseLevel
        changedAtMs = 0
        startupBaseLevel = nil
        startupUntilMs = 0
        trial = nil
        resting.removeAll()
        buckets.removeAll()
        lastReason = "稳态"
    }

    private func maybeStepUp(now: Int64, maxCap: Int, reason: String) {
        if now - changedAtMs < stepCooldownMs { return }
        let maxIdx = min(maxLadderIndex(maxCap), hardCapIndex(now))
        if level >= maxIdx { return }
        let next = level + 1
        if let rest = resting[next] {
            if rest.untilMs > now { return }
            resting.removeValue(forKey: next)
        }
        let baseline = windowThroughputBps(now)
        startupBaseLevel = nil
        startupUntilMs = 0
        trial = Trial(fromLevel: level, baselineBps: baseline, checkAtMs: now + trialMs)
        level = next
        changedAtMs = now
        lastReason = reason
    }

    private func hardCapIndex(_ now: Int64) -> Int {
        var cap = CDN_AUTO_CONCURRENCY_LADDER.count - 1
        var expired: [Int] = []
        for (idx, rest) in resting {
            if rest.untilMs <= now { expired.append(idx) }
            else if rest.hard && idx - 1 < cap { cap = max(idx - 1, 0) }
        }
        for idx in expired { resting.removeValue(forKey: idx) }
        return cap
    }

    private func isInHardPushback(_ now: Int64) -> Bool {
        resting.values.contains { $0.hard && $0.untilMs > now }
    }

    private func maxLadderIndex(_ maxCap: Int) -> Int {
        let cap = max(maxCap, 1)
        let idx = CDN_AUTO_CONCURRENCY_LADDER.lastIndex(where: { $0 <= cap }) ?? -1
        return idx >= 0 ? idx : 0
    }

    private func pruneBuckets(_ now: Int64) {
        while !buckets.isEmpty && now - buckets[0].atMs > windowMs { buckets.removeFirst() }
    }

    private func windowThroughputBps(_ now: Int64) -> Int64 {
        pruneBuckets(now)
        if buckets.isEmpty { return 0 }
        let totalBytes = buckets.reduce(Int64(0)) { $0 + $1.bytes }
        let spanMs = max(buckets.last!.atMs - buckets[0].atMs + bucketMs, 1_000)
        return totalBytes * 1_000 / spanMs
    }
}