import Foundation

/// 上游 LiveSuperChatExpiryPolicy.kt 的 Swift 对照：SuperChat 期限归一化、倒计时、去重与浮层显示。
struct LiveSuperChatIdentity: Equatable { let isSuperChat: Bool; let superChatId: Int64 }

enum LiveSuperChatExpiryPolicy {
    static let defaultDurationSec = 60
    static let shortDurationSec = 5
    static let shortPrice = 2

    private static func parsePrice(_ price: String) -> Int? {
        var value = price.trimmingCharacters(in: .whitespacesAndNewlines)
        if value.hasPrefix("¥") { value.removeFirst() }
        else if value.hasPrefix("￥") { value.removeFirst() }
        return Int(value)
    }

    static func resolveDurationSec(durationSec: Int, price: String = "") -> Int {
        if durationSec > 0 { return durationSec }
        if parsePrice(price) == shortPrice { return shortDurationSec }
        return defaultDurationSec
    }

    static func resolveEndTime(endTime: Int64, startTime: Int64, duration: Int, nowEpochSeconds: Int64, price: String = "") -> Int64 {
        if endTime > 0 { return endTime }
        let resolved = Int64(resolveDurationSec(durationSec: duration, price: price))
        if startTime > 0 { return startTime + resolved }
        return nowEpochSeconds + resolved
    }

    static func remainingSeconds(endTime: Int64, nowEpochSeconds: Int64) -> Int {
        Int(min(max(endTime - nowEpochSeconds, 0), Int64(Int32.max)))
    }

    static func shouldExpire(endTime: Int64, nowEpochSeconds: Int64) -> Bool {
        remainingSeconds(endTime: endTime, nowEpochSeconds: nowEpochSeconds) == 0
    }

    static func resolveFlashEndTime(endTime: Int64, receivedAt: Int64) -> Int64 {
        min(endTime, receivedAt + 10)
    }

    static func isDuplicate(incoming: LiveSuperChatIdentity, existing: [LiveSuperChatIdentity]) -> Bool {
        incoming.isSuperChat && incoming.superChatId > 0 && existing.contains { $0.isSuperChat && $0.superChatId == incoming.superChatId }
    }

    static func formatCountdown(remainingSec: Int) -> String {
        if remainingSec <= 0 { return "0s" }
        let minutes = remainingSec / 60
        let seconds = remainingSec % 60
        return minutes > 0 ? "\(minutes):\(String(format: "%02d", seconds))" : "\(seconds)s"
    }

    static func shouldShowFlash(showMediaOverlays: Bool, isLandscape: Bool, isDanmakuEnabled: Bool, flashEnabled: Bool) -> Bool {
        showMediaOverlays && flashEnabled && (isLandscape || isDanmakuEnabled)
    }
}