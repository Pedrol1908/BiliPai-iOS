import Foundation

/// 上游 settings/screen/LoginActivitySettingsScreen.kt 的 Swift 对照：登录活动设置页（按当前账号身份加载、空态、按设备/时间/地点展示记录、底部导航栏内边距与身份切换刷新）。
struct LoginActivityEntrySpec: Equatable {
    var id: String
    var deviceName: String
    var location: String
    var timeLabel: String
    var isCurrentDevice: Bool
}

struct LoginActivitySettingsScreenSpec: Equatable {
    var accountMid: Int64
    var entries: [LoginActivityEntrySpec]
    var showsEmptyState: Bool
    var isLoading: Bool
    var error: String?
    var appliesNavigationBarInsets: Bool = true
}

func resolveLoginActivitySettingsScreenSpec(accountMid: Int64, isLoading: Bool, error: String?, entries: [LoginActivityEntrySpec], currentDeviceName: String) -> LoginActivitySettingsScreenSpec {
    let trimmed = error?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let marked = entries.map { entry in
        LoginActivityEntrySpec(id: entry.id, deviceName: entry.deviceName, location: entry.location, timeLabel: entry.timeLabel, isCurrentDevice: entry.deviceName == currentDeviceName)
    }
    return LoginActivitySettingsScreenSpec(accountMid: accountMid, entries: marked, showsEmptyState: !isLoading && trimmed.isEmpty && entries.isEmpty, isLoading: isLoading, error: trimmed.isEmpty ? nil : trimmed)
}

func shouldReloadLoginActivityOnIdentityChange(previousMid: Int64, currentMid: Int64) -> Bool { previousMid != currentMid }