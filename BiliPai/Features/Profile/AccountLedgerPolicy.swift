import Foundation

/// 上游 AccountLedgerPolicy.kt 的 Swift 对照：硬币/经验明细类型标题与增减量格式化。
enum AccountLedgerKind: String, CaseIterable, Identifiable {
    case coins, experience
    var id: String { rawValue }
    var title: String { self == .coins ? "硬币明细" : "经验明细" }
}

enum LedgerDeltaDirection: Equatable { case increase, decrease, zero, unknown }
struct LedgerDelta: Equatable { let text: String; let direction: LedgerDeltaDirection }

enum AccountLedgerPolicy {
    static func formatLedgerDelta(_ delta: String?) -> LedgerDelta {
        let trimmed = (delta ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, trimmed.count <= 64, let amount = Decimal(string: trimmed, locale: Locale(identifier: "en_US_POSIX")) else {
            return LedgerDelta(text: "未知", direction: .unknown)
        }
        let normalized = NSDecimalNumber(decimal: amount).stringValue
        if amount == 0 { return LedgerDelta(text: "0", direction: .zero) }
        if amount > 0 { return LedgerDelta(text: "+\(normalized)", direction: .increase) }
        return LedgerDelta(text: normalized, direction: .decrease)
    }
}