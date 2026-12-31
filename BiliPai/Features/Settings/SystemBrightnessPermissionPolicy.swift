import Foundation

/// 上游 SystemBrightnessPermissionPolicy.kt 的 Swift 对照：系统亮度开关动作与归一化。
enum SystemBrightnessToggleAction: Equatable {
    case enable, disable, requestPermission
}

enum SystemBrightnessPermissionPolicy {
    static func resolveToggleAction(requestedEnabled: Bool, canWriteSystemSettings: Bool) -> SystemBrightnessToggleAction {
        if !requestedEnabled { return .disable }
        if canWriteSystemSettings { return .enable }
        return .requestPermission
    }

    static func normalizeSetting(storedEnabled: Bool, canWriteSystemSettings: Bool) -> Bool {
        storedEnabled && canWriteSystemSettings
    }
}
