import Foundation

/// 上游 SettingsEditState.kt 的 Swift 对照：
/// 页面尚未编辑时跟随存储；首次编辑后由本地草稿持有当前值。
final class SettingsEditState<Value> {
    private var currentValue: Value
    private var edited = false

    init(initialValue: Value) {
        currentValue = initialValue
    }

    func acceptStoredValue(_ value: Value) {
        if !edited { currentValue = value }
    }

    var value: Value {
        get { currentValue }
        set {
            edited = true
            currentValue = newValue
        }
    }

    var isEdited: Bool { edited }
}
