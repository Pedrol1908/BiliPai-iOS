import Foundation

/// 上游 BiliPaiJsLayoutPresetStore.kt 的 Swift 对照：.bplayout 布局预设模型、解析校验与本地存储。
struct BiliPaiJsLayoutPreset: Codable, Equatable {
    var formatVersion: Int = 1
    var name: String = ""
    var pluginId: String
    var moduleId: String
    var layout: String = "list"
    var params: [String: String] = [:]

    enum CodingKeys: String, CodingKey { case formatVersion, name, pluginId, moduleId, layout, params }

    init(formatVersion: Int = 1, name: String = "", pluginId: String, moduleId: String, layout: String = "list", params: [String: String] = [:]) {
        self.formatVersion = formatVersion
        self.name = name
        self.pluginId = pluginId
        self.moduleId = moduleId
        self.layout = layout
        self.params = params
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        formatVersion = try container.decodeIfPresent(Int.self, forKey: .formatVersion) ?? 1
        name = try container.decodeIfPresent(String.self, forKey: .name) ?? ""
        pluginId = try container.decode(String.self, forKey: .pluginId)
        moduleId = try container.decode(String.self, forKey: .moduleId)
        layout = try container.decodeIfPresent(String.self, forKey: .layout) ?? "list"
        params = try container.decodeIfPresent([String: String].self, forKey: .params) ?? [:]
    }
}

enum BiliPaiJsLayoutPresetError: LocalizedError {
    case unsupportedVersion(Int)
    case missingPluginId
    case missingModuleId
    case invalidLayout(String)

    var errorDescription: String? {
        switch self {
        case .unsupportedVersion(let version): return "不支持的 .bplayout 版本: \(version)"
        case .missingPluginId: return ".bplayout 缺少 pluginId"
        case .missingModuleId: return ".bplayout 缺少 moduleId"
        case .invalidLayout(let layout): return ".bplayout 布局无效: \(layout)"
        }
    }
}

enum BiliPaiJsLayoutPresetStore {
    private static let prefsName = "bilipai_js_layout_presets"
    private static let keyPrefix = "preset_"

    private static func defaults(_ override: UserDefaults?) -> UserDefaults {
        if let override { return override }
        return UserDefaults(suiteName: prefsName) ?? .standard
    }

    static func parsePreset(_ text: String) -> Result<BiliPaiJsLayoutPreset, Error> {
        do {
            let preset = try JSONDecoder().decode(BiliPaiJsLayoutPreset.self, from: Data(text.utf8))
            guard preset.formatVersion == 1 else { return .failure(BiliPaiJsLayoutPresetError.unsupportedVersion(preset.formatVersion)) }
            guard !preset.pluginId.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return .failure(BiliPaiJsLayoutPresetError.missingPluginId) }
            guard !preset.moduleId.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return .failure(BiliPaiJsLayoutPresetError.missingModuleId) }
            guard preset.layout == "list" || preset.layout == "grid" else { return .failure(BiliPaiJsLayoutPresetError.invalidLayout(preset.layout)) }
            return .success(preset)
        } catch {
            return .failure(error)
        }
    }

    static func encodePreset(_ preset: BiliPaiJsLayoutPreset) -> String {
        guard let data = try? JSONEncoder().encode(preset), let text = String(data: data, encoding: .utf8) else { return "{}" }
        return text
    }

    static func savePreset(_ preset: BiliPaiJsLayoutPreset, userDefaults: UserDefaults? = nil) {
        defaults(userDefaults).set(encodePreset(preset), forKey: prefsKey(pluginId: preset.pluginId, moduleId: preset.moduleId))
    }

    static func readPreset(pluginId: String, moduleId: String, userDefaults: UserDefaults? = nil) -> BiliPaiJsLayoutPreset? {
        guard let raw = defaults(userDefaults).string(forKey: prefsKey(pluginId: pluginId, moduleId: moduleId)) else { return nil }
        return try? JSONDecoder().decode(BiliPaiJsLayoutPreset.self, from: Data(raw.utf8))
    }

    static func removePreset(pluginId: String, moduleId: String, userDefaults: UserDefaults? = nil) {
        defaults(userDefaults).removeObject(forKey: prefsKey(pluginId: pluginId, moduleId: moduleId))
    }

    static func prefsKey(pluginId: String, moduleId: String) -> String {
        keyPrefix + safePart(pluginId) + "_" + safePart(moduleId)
    }

    private static func safePart(_ value: String) -> String {
        value.replacingOccurrences(of: "[^A-Za-z0-9_.-]", with: "_", options: .regularExpression)
    }
}