import SwiftUI

final class AppearanceSettings: ObservableObject {
    static let shared = AppearanceSettings()
    @Published var useRoseAccent: Bool { didSet { UserDefaults.standard.set(useRoseAccent, forKey: "bilipai.accent.rose") } }
    @Published var glassEnabled: Bool { didSet { UserDefaults.standard.set(glassEnabled, forKey: "bilipai.glass") } }
    @Published var eyeProtection: Bool { didSet { UserDefaults.standard.set(eyeProtection, forKey: "bilipai.eye") } }
    @Published var eyeWarmth: Double { didSet { UserDefaults.standard.set(eyeWarmth, forKey: "bilipai.eye.warmth") } }
    @Published var themeMode: String { didSet { UserDefaults.standard.set(themeMode, forKey: "bilipai.theme.mode") } }
    @Published var darkScheduleEnabled: Bool { didSet { UserDefaults.standard.set(darkScheduleEnabled, forKey: "bilipai.theme.schedule.enabled") } }
    @Published var darkScheduleStartMinute: Int { didSet { UserDefaults.standard.set(darkScheduleStartMinute, forKey: "bilipai.theme.schedule.start") } }
    @Published var darkScheduleEndMinute: Int { didSet { UserDefaults.standard.set(darkScheduleEndMinute, forKey: "bilipai.theme.schedule.end") } }
    @Published var filterStore = FeedFilterStore()

    init() {
        let u = UserDefaults.standard
        useRoseAccent = u.object(forKey: "bilipai.accent.rose") as? Bool ?? true
        glassEnabled = u.object(forKey: "bilipai.glass") as? Bool ?? true
        eyeProtection = u.object(forKey: "bilipai.eye") as? Bool ?? false
        eyeWarmth = u.object(forKey: "bilipai.eye.warmth") as? Double ?? 0.25
        themeMode = u.string(forKey: "bilipai.theme.mode") ?? "system"
        darkScheduleEnabled = u.object(forKey: "bilipai.theme.schedule.enabled") as? Bool ?? false
        darkScheduleStartMinute = u.object(forKey: "bilipai.theme.schedule.start") as? Int ?? 22 * 60
        darkScheduleEndMinute = u.object(forKey: "bilipai.theme.schedule.end") as? Int ?? 7 * 60
    }

    /// 定时深色主题判定（对齐上游 DarkThemeSchedule.isScheduledDarkTheme：支持跨午夜区间）
    func isScheduledDark(at date: Date = Date()) -> Bool {
        guard darkScheduleEnabled else { return false }
        let start = min(max(darkScheduleStartMinute, 0), 1439)
        let end = min(max(darkScheduleEndMinute, 0), 1439)
        if start == end { return false }
        let comps = Calendar.current.dateComponents([.hour, .minute], from: date)
        let now = (comps.hour ?? 0) * 60 + (comps.minute ?? 0)
        if start < end { return now >= start && now < end }
        return now >= start || now < end
    }

    /// 主题模式（对齐上游 AppThemeMode：跟随系统 / 浅色 / 深色）；定时深色生效时覆盖普通模式
    func preferredColorScheme(at date: Date = Date()) -> ColorScheme? {
        if isScheduledDark(at: date) { return .dark }
        switch themeMode {
        case "light": return .light
        case "dark": return .dark
        default: return nil
        }
    }

    var accent: Color { useRoseAccent ? BiliPalette.rose : BiliPalette.sky }

    func clearImageCache() {
        guard let caches = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first else { return }
        for item in (try? FileManager.default.contentsOfDirectory(at: caches, includingPropertiesForKeys: nil)) ?? [] {
            try? FileManager.default.removeItem(at: item)
        }
    }
}

struct AppearanceSettingsSheet: View {
    @ObservedObject var settings = AppearanceSettings.shared
    @ObservedObject var filterStore = AppearanceSettings.shared.filterStore
    @State private var ruleText = ""
    @State private var status = ""
    @State private var jsName = ""
    @State private var jsScript = ""
    @State private var jsStatus = ""
    @State private var jsPlugins: [String] = JSPluginRuntime.shared.pluginNames
    @Environment(\.dismiss) private var dismiss

    private func themeTimeBinding(_ keyPath: ReferenceWritableKeyPath<AppearanceSettings, Int>) -> Binding<Date> {
        Binding(
            get: {
                let minutes = settings[keyPath: keyPath]
                return Calendar.current.date(bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: Date()) ?? Date()
            },
            set: { newDate in
                let comps = Calendar.current.dateComponents([.hour, .minute], from: newDate)
                settings[keyPath: keyPath] = (comps.hour ?? 0) * 60 + (comps.minute ?? 0)
            }
        )
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("外观") {
                    Picker("主题模式", selection: $settings.themeMode) {
                        Text("跟随系统").tag("system")
                        Text("浅色").tag("light")
                        Text("深色").tag("dark")
                    }
                    Toggle("定时切换深色主题", isOn: $settings.darkScheduleEnabled)
                    if settings.darkScheduleEnabled {
                        DatePicker("开始时间", selection: themeTimeBinding(\.darkScheduleStartMinute), displayedComponents: .hourAndMinute)
                        DatePicker("结束时间", selection: themeTimeBinding(\.darkScheduleEndMinute), displayedComponents: .hourAndMinute)
                    }
                    Toggle("主色使用 B 站粉", isOn: $settings.useRoseAccent)
                    Toggle("液态玻璃 / 毛玻璃", isOn: $settings.glassEnabled)
                    Toggle("夜间护眼滤镜", isOn: $settings.eyeProtection)
                    if settings.eyeProtection {
                        Slider(value: $settings.eyeWarmth, in: 0.05...0.6)
                        Text("暖色强度 \(Int(settings.eyeWarmth * 100))%").font(.caption).foregroundStyle(.secondary)
                    }
                }
                Section("信息流过滤规则（.bp / JSON）") {
                    ForEach(filterStore.rules) { rule in
                        HStack {
                            Toggle(rule.name, isOn: Binding(
                                get: { rule.enabled },
                                set: { enabled in
                                    if let idx = filterStore.rules.firstIndex(where: { $0.id == rule.id }) {
                                        filterStore.rules[idx].enabled = enabled
                                    }
                                }
                            ))
                            Button(role: .destructive) { filterStore.remove(rule) } label: {
                                Image(systemName: "trash")
                            }
                        }
                    }
                    TextField("每行一个屏蔽词，或粘贴 JSON 规则", text: $ruleText)
                    Button("导入规则") {
                        status = filterStore.addRule(from: ruleText) ? "已导入" : "规则为空或格式错误"
                        ruleText = ""
                    }
                    if !status.isEmpty { Text(status).font(.caption).foregroundStyle(.secondary) }
                }
                Section("JS 过滤插件（JavaScriptCore）") {
                    ForEach(jsPlugins, id: \.self) { name in
                        HStack {
                            Text(name).font(.subheadline)
                            Spacer()
                            Button(role: .destructive) {
                                JSPluginRuntime.shared.remove(name)
                                jsPlugins = JSPluginRuntime.shared.pluginNames
                            } label: {
                                Image(systemName: "trash")
                            }
                        }
                    }
                    TextField("插件名称", text: $jsName)
                    TextEditor(text: $jsScript)
                        .frame(minHeight: 90)
                        .font(.caption.monospaced())
                    Button("安装 JS 插件") {
                        let ok = JSPluginRuntime.shared.install(name: jsName, script: jsScript)
                        jsStatus = ok ? "已安装：shouldHide(item) 过滤已生效" : "脚本无效：需定义 function shouldHide(item) { return true/false }"
                        if ok {
                            jsName = ""
                            jsScript = ""
                            jsPlugins = JSPluginRuntime.shared.pluginNames
                        }
                    }
                    Text("可用钩子：shouldHide(item) 过滤首页/搜索/分区/关注流；filterDanmaku(text) 屏蔽视频弹幕；filterLiveDanmaku(text) 屏蔽直播弹幕；filterComment(text) 屏蔽评论（返回 true 即屏蔽）。\n示例：function shouldHide(item) { return item.title.indexOf('广告') >= 0 }").font(.caption2).foregroundStyle(.secondary)
                    if !jsStatus.isEmpty { Text(jsStatus).font(.caption).foregroundStyle(.secondary) }
                }
                Section("存储") {
                    Button("清理图片缓存", role: .destructive) {
                        settings.clearImageCache()
                        status = "缓存已清理"
                    }
                    Button("清除搜索历史") {
                        UserDefaults.standard.removeObject(forKey: "bilipai.search.history")
                        status = "搜索历史已清除"
                    }
                    Button("清除播放进度记忆") {
                        PlaybackProgressStore.shared.clearAll()
                        status = "播放进度已清除"
                    }
                }
            }
            .navigationTitle("外观与插件规则")
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("完成") { dismiss() } } }
        }
    }
}