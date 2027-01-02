import Foundation

/// 上游 plugin/GamepadControlPlugin.kt 的 Swift 对照：多型号手柄全局操控插件（Xbox/PlayStation/Switch/通用手柄、隐藏键位显示、虚拟光标外观、自定义键位映射与配置写入互斥）。
let GAMEPAD_CONTROL_PLUGIN_ID = "GAMEPAD_CONTROL"

struct GamepadControlPluginSpec: Equatable {
    var id: String = GAMEPAD_CONTROL_PLUGIN_ID
    var name: String = "手柄控制"
    var supportedGamepads: [String] = ["XBOX", "PLAYSTATION", "SWITCH", "GENERIC"]
    var hideKeyboardOverlay: Bool
    var virtualCursorStyle: String
    var supportsCustomMapping: Bool = true
    var serializesConfigWrites: Bool = true
    var generation: Int64
}

func resolveGamepadControlPluginSpec(hideOverlay: Bool, cursorStyle: String, generation: Int64) -> GamepadControlPluginSpec {
    GamepadControlPluginSpec(hideKeyboardOverlay: hideOverlay, virtualCursorStyle: cursorStyle.isEmpty ? "DEFAULT" : cursorStyle, generation: max(generation, 0))
}

func shouldApplyGamepadMappingUpdate(candidateGeneration: Int64, latestGeneration: Int64) -> Bool {
    candidateGeneration >= latestGeneration
}