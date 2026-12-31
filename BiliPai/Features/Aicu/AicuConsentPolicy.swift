import Foundation
import CoreGraphics

/// 上游 AicuConsentPolicy.kt 的 Swift 对照：Aicu 免责声明与前台可见计时。
enum AicuConsentPolicy {
    static let disclaimerVersion = 1
    static let disclaimerDelayMs: Int64 = 5000
    static let disclaimerText = "查询数据由 Aicu 提供，可能不完整、过时或错误，不代表 BiliPai 的判断。\n\n查询会将目标 UID 和筛选条件发送给 Aicu，不发送你的 B 站登录凭据。\n\n请勿将查询结果用于骚扰、曝光私人信息或其他侵害权益的行为。\n\n服务可能排队、限流或不可用，查询结果不保证持续可获取。"

    static func shouldUseLiquidTabs(enabled: Bool, sdkInt: Int, availableWidthDp: CGFloat, fontScale: CGFloat, hasBackdrop: Bool) -> Bool {
        enabled && sdkInt >= 33 && hasBackdrop && fontScale <= 1.3 && availableWidthDp >= 300 * max(fontScale, 1)
    }
}

/// 仅统计前台可见时间，不持久化。
final class AicuConsentTimer {
    private let nowMs: () -> Int64
    private var visibleSince: Int64?
    private var elapsedMs: Int64 = 0

    init(nowMs: @escaping () -> Int64) {
        self.nowMs = nowMs
    }

    func setVisible(_ visible: Bool) {
        if visible && visibleSince == nil { visibleSince = nowMs() }
        if !visible {
            if let visibleSince {
                elapsedMs += max(nowMs() - visibleSince, 0)
            }
            visibleSince = nil
        }
    }

    func remainingMs() -> Int64 {
        let activeElapsed = visibleSince.map { max(nowMs() - $0, 0) } ?? 0
        return max(AicuConsentPolicy.disclaimerDelayMs - elapsedMs - activeElapsed, 0)
    }

    func remainingSeconds() -> Int {
        Int((remainingMs() + 999) / 1000)
    }
}
