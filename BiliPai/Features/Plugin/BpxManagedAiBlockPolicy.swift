import Foundation

/// 上游 plugin/bpx/BpxManagedAiBlock.kt 的 Swift 对照：BPX 宿主托管 AI 摘要块（默认 180s 区间、时间区间格式化、9 种拒绝原因文案与授权撤销即取消）。
let BPX_MANAGED_AI_DEFAULT_WINDOW_SEC: Double = 180.0

struct BpxManagedAiWindowSpec: Equatable {
    var startSec: Double
    var endSec: Double
    var isValid: Bool
    var rangeLabel: String
}

func resolveBpxManagedAiWindow(windowStartSec: Double?, windowEndSec: Double?) -> BpxManagedAiWindowSpec {
    let start = max(windowStartSec ?? 0, 0)
    let end = max(windowEndSec ?? (start + BPX_MANAGED_AI_DEFAULT_WINDOW_SEC), start)
    return BpxManagedAiWindowSpec(startSec: start, endSec: end, isValid: end > start, rangeLabel: "\(Int(start))s – \(Int(end))s")
}

func formatBpxManagedAiSec(_ seconds: Double) -> String { "\(Int(seconds))s" }

enum BpxManagedAiDecisionReasonSpec: String, Equatable, CaseIterable {
    case hostVersionTooOld = "HOST_VERSION_TOO_OLD"
    case hostManagedAiDisabled = "HOST_MANAGED_AI_DISABLED"
    case extensionNotInstalledOrDisabled = "EXTENSION_NOT_INSTALLED_OR_DISABLED"
    case extensionModifiedOrReactivated = "EXTENSION_MODIFIED_OR_REACTIVATED"
    case accountChanged = "ACCOUNT_CHANGED"
    case consentNotGrantedOrRevoked = "CONSENT_NOT_GRANTED_OR_REVOKED"
    case externalAgentToolForbidden = "EXTERNAL_AGENT_TOOL_FORBIDDEN"
    case invalidWindow = "INVALID_WINDOW"
    case allowed = "ALLOWED"
}

func resolveBpxManagedAiDecisionMessage(_ reason: BpxManagedAiDecisionReasonSpec) -> String {
    switch reason {
    case .hostVersionTooOld: return "当前版本暂未开放扩展托管 AI"
    case .hostManagedAiDisabled: return "扩展运行已暂停，无法执行托管摘要"
    case .extensionNotInstalledOrDisabled: return "扩展已停用或已卸载"
    case .extensionModifiedOrReactivated: return "扩展状态已更新，请重新打开面板后再试"
    case .accountChanged: return "账号会话已切换，已取消托管摘要"
    case .consentNotGrantedOrRevoked: return "托管摘要授权已撤销，请重新确认"
    case .externalAgentToolForbidden: return "该扩展声明了未获批的外部工具能力，已拒绝托管推理"
    case .invalidWindow: return "请求的时间区间无效"
    case .allowed: return ""
    }
}

func isBpxManagedAiRequestAllowed(_ reason: BpxManagedAiDecisionReasonSpec, windowValid: Bool) -> Bool { reason == .allowed && windowValid }