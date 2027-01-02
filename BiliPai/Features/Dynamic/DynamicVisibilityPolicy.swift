import Foundation

/// 上游 dynamic/visibility/DynamicVisibilityCheck.kt 的 Swift 对照：动态可见性状态判定、发布后检查门控与账号隔离的反馈通知队列。
enum DynamicVisibilityStatus: String, Equatable {
    case visible = "VISIBLE"
    case unavailable = "UNAVAILABLE"
    case unknown = "UNKNOWN"

    var message: String {
        switch self {
        case .visible: return "未登录时也能看到这条动态。"
        case .unavailable: return "未登录时暂时看不到这条动态，可能还在审核，也可能有可见范围限制。可以稍后再检查。"
        case .unknown: return "这次没能完成检查，请稍后再试。检查失败不代表动态不可见。"
        }
    }
}

func resolveDynamicVisibilityStatus(code: Int, hasItem: Bool) -> DynamicVisibilityStatus {
    if code == 0 && hasItem { return .visible }
    if code == -404 { return .unavailable }
    return .unknown
}

struct DynamicVisibilityNotice: Equatable {
    var accountIdentity: String
    var dynamicId: String
    var status: DynamicVisibilityStatus
    var text: String? = nil
    var manual: Bool = false
}

/// 仅保存当前账号已完成的检查结果；同一动态覆盖旧结果，最多保留 8 条。
final class DynamicVisibilityFeedbackStore {
    private(set) var notices: [DynamicVisibilityNotice] = []
    var currentAccountIdentity: String = ""

    func offer(_ notice: DynamicVisibilityNotice) {
        if !currentAccountIdentity.isEmpty && currentAccountIdentity != notice.accountIdentity { return }
        notices.removeAll { $0.accountIdentity == notice.accountIdentity && $0.dynamicId == notice.dynamicId }
        notices.append(notice)
        if notices.count > 8 { notices = Array(notices.suffix(8)) }
    }

    func dismiss(_ notice: DynamicVisibilityNotice) {
        notices.removeAll { $0 == notice }
    }

    func retainAccount(_ identity: String) {
        notices = notices.filter { $0.accountIdentity == identity }
    }

    func setCurrentAccount(_ identity: String) {
        currentAccountIdentity = identity
    }
}

func shouldCheckPublishedDynamic(dynamicId: String, privatePublication: Bool, scheduledPublication: Bool) -> Bool {
    !dynamicId.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !privatePublication && !scheduledPublication
}

/// 发布后检查门控：仅当前账号且开启可见性检查时执行，延迟 5 秒；失败以 UNKNOWN 反馈，不改变发布结果。
func shouldRunDynamicVisibilityCheck(dynamicId: String, privatePublication: Bool, scheduledPublication: Bool, isCurrentAccount: Bool, checkEnabled: Bool) -> Bool {
    shouldCheckPublishedDynamic(dynamicId: dynamicId, privatePublication: privatePublication, scheduledPublication: scheduledPublication) && isCurrentAccount && checkEnabled
}

func resolveDynamicVisibilityNotice(accountIdentity: String, dynamicId: String, status: DynamicVisibilityStatus, text: String? = nil, manual: Bool = false) -> DynamicVisibilityNotice {
    DynamicVisibilityNotice(accountIdentity: accountIdentity, dynamicId: dynamicId, status: status, text: text, manual: manual)
}