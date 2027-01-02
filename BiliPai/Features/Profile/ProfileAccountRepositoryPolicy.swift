import Foundation

/// 上游 profile/ProfileAccountRepository.kt 的 Swift 对照：账号资料字段提交（昵称/性别/生日字段映射、账号切换与未登录校验、头像压缩上传与错误提示）。
enum ProfileAccountField: String, CaseIterable, Equatable {
    case name = "uname", sex = "sex", birthday = "birthday"
    var parameter: String { rawValue }
}

struct ProfileAccountUpdateRequest: Equatable {
    var field: ProfileAccountField
    var value: String
    var accountMid: Int64
    var csrf: String
}

func shouldAllowProfileAccountUpdate(expectedMid: Int64?, currentMid: Int64?) -> Bool {
    guard let expectedMid = expectedMid, let currentMid = currentMid else { return false }
    return expectedMid > 0 && expectedMid == currentMid
}

func resolveProfileAccountErrorMessage(accountSwitched: Bool, loggedIn: Bool, fallback: String?) -> String? {
    if accountSwitched { return "账号已切换，请重新操作" }
    if !loggedIn { return "请先登录" }
    let trimmed = fallback?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return trimmed.isEmpty ? nil : trimmed
}

func resolveProfileAvatarUploadMaxBytes() -> Int { 2 * 1024 * 1024 }