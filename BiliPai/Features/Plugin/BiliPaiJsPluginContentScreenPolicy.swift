import Foundation

/// 上游 plugin/js/BiliPaiJsPluginContentScreen.kt 的 Swift 对照：BiliPai JS 插件内容页（网格 2 列与双指缩放 2..4 列、分页参数存在从 1 起否则 0、参数值 saved>preset>default、模块 id 回退 functionName 与 js_param_ 偏好键）。
let BILI_PAI_JS_GRID_COLUMNS = 2
let BILI_PAI_JS_PINCH_COLUMN_MIN = 2
let BILI_PAI_JS_PINCH_COLUMN_MAX = 4
let BILI_PAI_JS_PARAM_PREFS_NAME = "bilipai_js_plugin_params"

func resolveBiliPaiJsInitialPageSpec(hasPageParam: Bool) -> Int { hasPageParam ? 1 : 0 }

func resolveBiliPaiJsInitialParamValuesSpec(paramNames: [String], defaults: [String: String], savedValues: [String: String], presetValues: [String: String]) -> [String: String] {
    var result: [String: String] = [:]
    for name in paramNames {
        result[name] = savedValues[name] ?? presetValues[name] ?? defaults[name] ?? ""
    }
    return result
}

func resolveBiliPaiJsModuleIdSpec(moduleId: String, functionName: String) -> String {
    let trimmed = moduleId.trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty ? functionName : trimmed
}

func safePreferencePartSpec(_ raw: String) -> String {
    String(raw.map { character in
        character.isLetter || character.isNumber || character == "_" || character == "-" ? character : "_"
    })
}

func buildBiliPaiJsParamPreferenceKeySpec(pluginId: String, moduleId: String, paramName: String) -> String {
    "js_param_\(safePreferencePartSpec(pluginId))_\(safePreferencePartSpec(moduleId))_\(safePreferencePartSpec(paramName))"
}

func resolveBiliPaiJsImagePreviewRequestSpec(images: [String], index: Int) -> (images: [String], initialIndex: Int)? {
    let candidates = images.filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    if candidates.isEmpty || index < 0 || index >= candidates.count { return nil }
    return (candidates, index)
}