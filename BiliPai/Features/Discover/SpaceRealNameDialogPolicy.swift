import Foundation

/// 上游 space/SpaceRealNameDialog.kt 的 Swift 对照：空间实名认证弹窗（从 `bilibili://space/realname/<mid>` 解析 UP 主 ID，类型回退、加载/成功/失败状态与跳转）。
let SPACE_REAL_NAME_URI_PREFIX = "bilibili://space/realname/"

func resolveSpaceRealNameMid(uri: String, tagType: String, fallbackMid: Int64) -> Int64? {
    let trimmed = uri.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.lowercased().hasPrefix(SPACE_REAL_NAME_URI_PREFIX) {
        var raw = String(trimmed.dropFirst(SPACE_REAL_NAME_URI_PREFIX.count))
        if let slash = raw.firstIndex(of: "/") { raw = String(raw[..<slash]) }
        if let query = raw.firstIndex(of: "?") { raw = String(raw[..<query]) }
        if let hash = raw.firstIndex(of: "#") { raw = String(raw[..<hash]) }
        if let mid = Int64(raw), mid > 0 { return mid }
    }
    return (tagType == "real_name" && fallbackMid > 0) ? fallbackMid : nil
}

enum SpaceRealNameDialogState: String, Equatable { case loading, success, failed, notRequired }

func resolveSpaceRealNameDialogState(mid: Int64?, resultVerified: Bool?, resultRequiresVerification: Bool?, errorMessage: String?) -> SpaceRealNameDialogState {
    if mid == nil { return .notRequired }
    if let errorMessage = errorMessage, !errorMessage.isEmpty { return .failed }
    if let resultRequiresVerification = resultRequiresVerification, !resultRequiresVerification { return .notRequired }
    if let resultVerified = resultVerified { return resultVerified ? .success : .failed }
    return .loading
}

func resolveSpaceRealNameVerifyUrl(mid: Int64) -> String { "\(SPACE_REAL_NAME_URI_PREFIX)\(mid)" }