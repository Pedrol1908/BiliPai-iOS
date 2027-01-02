import Foundation

/// 上游 settings/SettingsSectionFocus.kt 的 Swift 对照：设置分组焦点定位与来源/目标页并存时的清除门控。
enum SettingsSectionFocusOutcome: Equatable {
    case ignoredWrongTarget
    case clearObsoleteRequest
    case animateScroll(index: Int)
    case directScroll(index: Int)
}

func resolveSettingsSectionFocusOutcome(request: SettingsSearchFocusRequest?, target: SettingsSearchTarget, sectionKeys: [String], hasDetailForFocus: Bool, legacyKeys: [String: String] = [:]) -> SettingsSectionFocusOutcome {
    guard let current = request else { return .ignoredWrongTarget }
    if current.target != target { return .ignoredWrongTarget }
    let fallbackKey = legacyKeys[current.focusId] ?? current.focusId
    if let index = resolveSettingsSectionFocusIndex(sectionKeys: sectionKeys, settingId: current.settingId, fallbackKey: fallbackKey) {
        // 形变期间来源页与目标页同时存在，来源页不能清除另一个分组的定位。
        return current.settingId == nil ? .animateScroll(index: index) : .directScroll(index: index)
    }
    if hasDetailForFocus { return .ignoredWrongTarget }
    return .clearObsoleteRequest
}

func shouldAnimateSettingsSectionFocusScroll(_ request: SettingsSearchFocusRequest) -> Bool {
    request.settingId == nil
}