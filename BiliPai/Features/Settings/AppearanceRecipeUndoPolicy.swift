import Foundation

/// 上游 settings/AppearanceRecipeStore.kt 的 Swift 对照：外观场景配方应用与撤销（仅恢复实际改变且当前值仍匹配的键）。
enum AppearanceSceneRecipe: String, CaseIterable, Equatable {
    case nativeMd3 = "NATIVE_MD3"
    case fluidMiuix = "FLUID_MIUIX"
    case liquidGlass = "LIQUID_GLASS"
    case midnightAmoled = "MIDNIGHT_AMOLED"
}

struct AppearanceRecipePreferenceState: Equatable {
    var uiStyle: String = "material3"
    var followWallpaperColor: Bool = false
    var liquidGlassEnabled: Bool = false
    var darkScheduleEnabled: Bool = false
    var themeMode: String = "system"
    var darkThemeStyle: String = "default"

    func value(forKey key: String) -> String? {
        switch key {
        case "uiStyle": return uiStyle
        case "md3ColorSource": return followWallpaperColor ? "followWallpaper" : "custom"
        case "liquidGlassEnabled": return liquidGlassEnabled ? "true" : "false"
        case "darkScheduleEnabled": return darkScheduleEnabled ? "true" : "false"
        case "themeMode": return themeMode
        case "darkThemeStyle": return darkThemeStyle
        default: return nil
        }
    }

    mutating func setValue(_ value: String?, forKey key: String) {
        guard let value = value else { return }
        switch key {
        case "uiStyle": uiStyle = value
        case "md3ColorSource": followWallpaperColor = value == "followWallpaper"
        case "liquidGlassEnabled": liquidGlassEnabled = value == "true"
        case "darkScheduleEnabled": darkScheduleEnabled = value == "true"
        case "themeMode": themeMode = value
        case "darkThemeStyle": darkThemeStyle = value
        default: break
        }
    }
}

struct AppearanceRecipeChange: Equatable {
    let key: String
    let oldValue: String?
    let appliedValue: String?
    var changed: Bool { oldValue != appliedValue }
}

struct AppearanceRecipeUndo: Equatable {
    let recipe: AppearanceSceneRecipe
    let changes: [AppearanceRecipeChange]

    func matches(_ current: AppearanceRecipePreferenceState) -> Bool {
        changes.allSatisfy { current.value(forKey: $0.key) == $0.appliedValue }
    }

    @discardableResult
    func restore(_ current: inout AppearanceRecipePreferenceState) -> Bool {
        if !changes.allSatisfy({ current.value(forKey: $0.key) == $0.appliedValue }) { return false }
        for change in changes where change.changed {
            current.setValue(change.oldValue, forKey: change.key)
        }
        return true
    }
}

private func recipeKeys(_ recipe: AppearanceSceneRecipe) -> [String] {
    let colors = ["md3ColorSource"]
    let presentation = ["uiStyle"]
    let glass = ["liquidGlassEnabled"]
    switch recipe {
    case .nativeMd3: return presentation + glass + colors
    case .fluidMiuix: return presentation + glass
    case .liquidGlass: return glass + colors
    case .midnightAmoled: return ["darkScheduleEnabled", "themeMode", "darkThemeStyle"]
    }
}

func applyAppearanceRecipe(_ state: inout AppearanceRecipePreferenceState, recipe: AppearanceSceneRecipe) -> AppearanceRecipeUndo? {
    let keys = recipeKeys(recipe)
    let before = keys.map { ($0, state.value(forKey: $0)) }
    switch recipe {
    case .nativeMd3:
        state.setValue("material3", forKey: "uiStyle")
        state.setValue("followWallpaper", forKey: "md3ColorSource")
    case .fluidMiuix:
        state.setValue("miuix", forKey: "uiStyle")
    case .liquidGlass:
        state.setValue("true", forKey: "liquidGlassEnabled")
        state.setValue("followWallpaper", forKey: "md3ColorSource")
    case .midnightAmoled:
        state.setValue("false", forKey: "darkScheduleEnabled")
        state.setValue("dark", forKey: "themeMode")
        state.setValue("amoled", forKey: "darkThemeStyle")
    }
    let changes = before.map { key, old in
        AppearanceRecipeChange(key: key, oldValue: old, appliedValue: state.value(forKey: key))
    }
    return changes.contains(where: { $0.changed }) ? AppearanceRecipeUndo(recipe: recipe, changes: changes) : nil
}