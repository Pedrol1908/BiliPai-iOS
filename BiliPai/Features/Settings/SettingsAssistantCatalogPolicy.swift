import Foundation

/// 上游 SettingsAssistantCatalogPolicy.kt 的 Swift 对照：设置助手分类总览、目录分组与按分类/关键词过滤。
let SETTINGS_ASSISTANT_SETTING_ID = "settings.assistant"
let SETTINGS_CROSS_DOMAIN_GUIDE = "关键规则与联动说明：\n- 后台播放与「离开播放页后停止」互斥；开启后台播放会自动关闭「离开播放页后停止」。\n- 「双指上下调速」与「双指左右调速」互斥；开启其中一项会自动关闭另一项。\n- 界面风格（Material 3 / Miuix）决定基础字阶、形状与反馈；Android 13+ 液态玻璃是叠加的光学材质，开启后会同步关闭顶部栏与底栏磨砂以避免双重模糊叠加；微调液态玻璃高级数值会自动将材质预设切换为「自定」。\n- 一镜到底动效支持直接调整预设、缓动曲线、展开时长、返回时长比例、自定义进出场贝塞尔、物理弹簧、散焦节奏与大屏时长缩放；调整任一自定义曲线/时长/弹簧参数会自动将预设切换为「自定义」。\n- 内置插件与 BPX 外部扩展相互独立；外部扩展受能力白名单与网络域名限制，不能直接读写全部设置。\n- 设置分享仅导出白名单非敏感项；API Key、Cookie、登录令牌和插件密钥不会出现在导出或模型上下文中。\n- 播放页临时调整（倍速、比例等）与「记住播放器设置」开关关联，默认按设置页说明决定保存范围。"

struct SettingsCatalogEntry: Equatable {
    var settingId: String = ""
    var title: String = ""
    var subtitle: String = ""
    var path: String = ""
    var page: SettingsRootCategory? = nil
    var target: String? = nil
}

struct SettingsCatalogGroup: Equatable {
    let category: SettingsRootCategory
    let items: [SettingsCatalogEntry]
}

enum SettingsAssistantCatalogPolicy {
    static func buildSettingsCategoryOverview(categories: [SettingsRootCategory] = SettingsRootCategory.allCases) -> String {
        var lines: [String] = ["BiliPai 设置分类总览："]
        for category in categories { lines.append("- " + category.title + "：" + category.subtitle) }
        return lines.joined(separator: "\n")
    }

    static func groupSettingsCatalogByCategory(entries: [SettingsCatalogEntry], orderedCategories: [SettingsRootCategory] = SettingsRootCategory.allCases) -> [SettingsCatalogGroup] {
        if entries.isEmpty { return [] }
        var grouped: [String: [SettingsCatalogEntry]] = [:]
        var order: [String] = []
        var seenIds = Set<String>()
        for entry in entries {
            if entry.settingId == SETTINGS_ASSISTANT_SETTING_ID { continue }
            if !seenIds.insert(entry.settingId).inserted { continue }
            let rawCategory = entry.page ?? .other
            let key = rawCategory.rawValue
            if grouped[key] == nil { order.append(key) }
            grouped[key, default: []].append(entry)
        }
        var result: [SettingsCatalogGroup] = []
        for category in orderedCategories {
            if let list = grouped[category.rawValue], !list.isEmpty {
                result.append(SettingsCatalogGroup(category: category, items: list))
                grouped.removeValue(forKey: category.rawValue)
            }
        }
        for key in order {
            if let list = grouped[key], !list.isEmpty, let category = SettingsRootCategory(rawValue: key) {
                result.append(SettingsCatalogGroup(category: category, items: list))
            }
        }
        return result
    }

    static func filterSettingsCatalogGroups(groups: [SettingsCatalogGroup], selectedCategory: SettingsRootCategory?, query: String) -> [SettingsCatalogGroup] {
        let scoped = selectedCategory == nil ? groups : groups.filter { $0.category == selectedCategory }
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if q.isEmpty { return scoped }
        var result: [SettingsCatalogGroup] = []
        for group in scoped {
            let matches = group.items.filter { item in
                item.title.lowercased().contains(q) || item.subtitle.lowercased().contains(q) || item.path.lowercased().contains(q) || group.category.title.lowercased().contains(q)
            }
            if !matches.isEmpty { result.append(SettingsCatalogGroup(category: group.category, items: matches)) }
        }
        return result
    }
}