import Foundation

/// 上游 settings/SettingsLocalBackHandler.kt 的 Swift 对照：设置内局部返回（overlay/下钻/搜索态）受全局预测性返回开关控制，关闭后仍可边缘返回并直接完成。
struct SettingsLocalBackHandlerState: Equatable {
    var backEnabled: Bool = true
    var predictiveBackEnabled: Bool = true
    var suppressesPageFreeDragReturn: Bool = true
}

func resolveSettingsLocalBackHandlerState(enabled: Bool, predictiveBackGestureEnabled: Bool) -> SettingsLocalBackHandlerState {
    SettingsLocalBackHandlerState(backEnabled: enabled, predictiveBackEnabled: predictiveBackGestureEnabled, suppressesPageFreeDragReturn: enabled)
}

func shouldCompleteSettingsBackWithoutPreview(enabled: Bool, predictiveBackEnabled: Bool) -> Bool {
    enabled && !predictiveBackEnabled
}

func shouldConsumeSettingsLocalBack(enabled: Bool) -> Bool { enabled }