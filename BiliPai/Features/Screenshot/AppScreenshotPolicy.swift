import Foundation

/// 上游 AppScreenshotPolicy.kt 的 Swift 对照：应用内截图手势模式、触发判定与文件名。
enum AppScreenshotGestureMode: Int, CaseIterable, Identifiable {
    case topRightTwoFingerLongPress = 0
    case threeFingerSwipeDown = 1
    case disabled = 2
    var id: Int { rawValue }
    var label: String {
        switch self {
        case .topRightTwoFingerLongPress: return "右上角双指长按"
        case .threeFingerSwipeDown: return "三指下滑"
        case .disabled: return "关闭"
        }
    }
    var description: String {
        switch self {
        case .topRightTwoFingerLongPress: return "双指按住右上角约 0.6 秒，避免和系统三指截图冲突"
        case .threeFingerSwipeDown: return "可能与部分国产系统截图手势冲突"
        case .disabled: return "关闭手势触发，仅保留设置开关"
        }
    }
    static func fromValue(_ value: Int) -> AppScreenshotGestureMode { AppScreenshotGestureMode(rawValue: value) ?? .topRightTwoFingerLongPress }
}

enum AppScreenshotResult: Equatable { case success, captureFailed, saveFailed, blocked }
struct AppScreenshotPointerPosition: Equatable { let x: Float; let y: Float }

enum AppScreenshotPolicy {
    static let topRightLongPressMillis: Int64 = 600

    static func shouldOfferAppScreenshotShare(isLandscape: Bool, result: AppScreenshotResult, hasShareUri: Bool) -> Bool {
        isLandscape && result == .success && hasShareUri
    }

    static func shouldTriggerTopRightTwoFingerLongPress(enabled: Bool, blocked: Bool, pointerCount: Int, pointerPositions: [AppScreenshotPointerPosition], elapsedMillis: Int64, screenWidthPx: Float, hotZoneSizePx: Float, requiredLongPressMillis: Int64 = topRightLongPressMillis) -> Bool {
        if !enabled || blocked { return false }
        if pointerCount != 2 || pointerPositions.count != 2 { return false }
        if elapsedMillis < requiredLongPressMillis { return false }
        if screenWidthPx <= 0 || hotZoneSizePx <= 0 { return false }
        let hotZoneLeft = screenWidthPx - hotZoneSizePx
        return pointerPositions.allSatisfy { position in
            position.x >= hotZoneLeft && position.x <= screenWidthPx && position.y >= 0 && position.y <= hotZoneSizePx
        }
    }

    static func shouldTriggerThreeFingerSwipeDown(enabled: Bool, blocked: Bool, mode: AppScreenshotGestureMode, pointerCount: Int, totalDragX: Float, totalDragY: Float, triggerDistancePx: Float, maxHorizontalToVerticalRatio: Float) -> Bool {
        if !enabled || blocked { return false }
        if mode != .threeFingerSwipeDown { return false }
        if pointerCount != 3 { return false }
        if triggerDistancePx <= 0 || maxHorizontalToVerticalRatio < 0 { return false }
        if totalDragY < triggerDistancePx { return false }
        return abs(totalDragX) <= abs(totalDragY) * maxHorizontalToVerticalRatio
    }

    static func buildAppScreenshotFileName(timestampMs: Int64 = Int64(Date().timeIntervalSince1970 * 1000), prefix: String = "BiliPai") -> String {
        let illegal = try! NSRegularExpression(pattern: "[\\\\/:*?\"<>|\\p{Cntrl}]")
        let ns = prefix as NSString
        var safePrefix = illegal.stringByReplacingMatches(in: prefix, range: NSRange(location: 0, length: ns.length), withTemplate: "_")
        safePrefix = safePrefix.trimmingCharacters(in: .whitespacesAndNewlines)
        if safePrefix.isEmpty { safePrefix = "BiliPai" }
        if safePrefix.count > 64 { safePrefix = String(safePrefix.prefix(64)) }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyyMMdd-HHmmss"
        let date = Date(timeIntervalSince1970: Double(timestampMs) / 1000)
        return "\(safePrefix)_\(formatter.string(from: date)).png"
    }
}