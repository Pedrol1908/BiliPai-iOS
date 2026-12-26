import SwiftUI

final class AppearanceSettings: ObservableObject {
    static let shared = AppearanceSettings()
    @Published var useRoseAccent: Bool { didSet { UserDefaults.standard.set(useRoseAccent, forKey: "bilipai.accent.rose") } }
    @Published var glassEnabled: Bool { didSet { UserDefaults.standard.set(glassEnabled, forKey: "bilipai.glass") } }
    @Published var eyeProtection: Bool { didSet { UserDefaults.standard.set(eyeProtection, forKey: "bilipai.eye") } }
    @Published var eyeWarmth: Double { didSet { UserDefaults.standard.set(eyeWarmth, forKey: "bilipai.eye.warmth") } }
    @Published var filterStore = FeedFilterStore()

    init() {
        let u = UserDefaults.standard
        useRoseAccent = u.object(forKey: "bilipai.accent.rose") as? Bool ?? true
        glassEnabled = u.object(forKey: "bilipai.glass") as? Bool ?? true
        eyeProtection = u.object(forKey: "bilipai.eye") as? Bool ?? false
        eyeWarmth = u.object(forKey: "bilipai.eye.warmth") as? Double ?? 0.25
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
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("外观") {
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
                Section("存储") {
                    Button("清理图片缓存", role: .destructive) {
                        settings.clearImageCache()
                        status = "缓存已清理"
                    }
                }
            }
            .navigationTitle("外观与插件规则")
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("完成") { dismiss() } } }
        }
    }
}