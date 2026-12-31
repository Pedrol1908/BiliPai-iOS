import SwiftUI
import UniformTypeIdentifiers
import Foundation
import PhotosUI
import UIKit

struct AppearanceRecipe: Identifiable, Equatable {
    let id: String
    let title: String
    let summary: String
    let icon: String
    let useRoseAccent: Bool
    let glassEnabled: Bool
    let eyeProtection: Bool
    let eyeWarmth: Double
    let themeMode: String
    let darkScheduleEnabled: Bool
}

struct AppearanceSnapshot: Equatable {
    let useRoseAccent: Bool
    let glassEnabled: Bool
    let eyeProtection: Bool
    let eyeWarmth: Double
    let themeMode: String
    let darkScheduleEnabled: Bool
    let darkScheduleStartMinute: Int
    let darkScheduleEndMinute: Int
}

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
    @Published var fontSizePreset: String { didSet { UserDefaults.standard.set(fontSizePreset, forKey: "bilipai.font.preset") } }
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
        fontSizePreset = u.string(forKey: "bilipai.font.preset") ?? "standard"
        _ = NotificationCenter.default.addObserver(forName: .settingsBackupRestored, object: nil, queue: .main) { [weak self] _ in
            self?.reloadFromDefaults()
        }
    }

    /// 从 UserDefaults 重新载入外观设置（设置备份恢复后刷新）
    func reloadFromDefaults() {
        let u = UserDefaults.standard
        useRoseAccent = u.object(forKey: "bilipai.accent.rose") as? Bool ?? true
        glassEnabled = u.object(forKey: "bilipai.glass") as? Bool ?? true
        eyeProtection = u.object(forKey: "bilipai.eye") as? Bool ?? false
        eyeWarmth = u.object(forKey: "bilipai.eye.warmth") as? Double ?? 0.25
        themeMode = u.string(forKey: "bilipai.theme.mode") ?? "system"
        darkScheduleEnabled = u.object(forKey: "bilipai.theme.schedule.enabled") as? Bool ?? false
        darkScheduleStartMinute = u.object(forKey: "bilipai.theme.schedule.start") as? Int ?? 22 * 60
        darkScheduleEndMinute = u.object(forKey: "bilipai.theme.schedule.end") as? Int ?? 7 * 60
        fontSizePreset = u.string(forKey: "bilipai.font.preset") ?? "standard"
    }

    /// 应用字体大小（对齐上游 appFontSizePreset 的 iOS Dynamic Type 等效实现）
    var dynamicTypeSize: DynamicTypeSize {
        switch fontSizePreset {
        case "small": return .small
        case "large": return .xLarge
        case "xlarge": return .xxLarge
        default: return .large
        }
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

    /// 外观配方（对齐上游 AppearanceRecipeStore / AppearanceRecipeDialog：场景预设 + 可撤销）
    static let recipes: [AppearanceRecipe] = [
        AppearanceRecipe(id: "native", title: "原生质感", summary: "B 站粉主色、毛玻璃表面、跟随系统主题", icon: "square.stack.3d.up.fill", useRoseAccent: true, glassEnabled: true, eyeProtection: false, eyeWarmth: 0.25, themeMode: "system", darkScheduleEnabled: false),
        AppearanceRecipe(id: "fluid", title: "清透流体", summary: "天空蓝主色、关闭毛玻璃、跟随系统主题", icon: "drop.fill", useRoseAccent: false, glassEnabled: false, eyeProtection: false, eyeWarmth: 0.25, themeMode: "system", darkScheduleEnabled: false),
        AppearanceRecipe(id: "glass", title: "液态玻璃", summary: "B 站粉主色、开启毛玻璃、固定浅色主题", icon: "sparkles", useRoseAccent: true, glassEnabled: true, eyeProtection: false, eyeWarmth: 0.25, themeMode: "light", darkScheduleEnabled: false),
        AppearanceRecipe(id: "midnight", title: "午夜纯黑", summary: "固定深色主题、关闭定时切换、关闭护眼", icon: "moon.stars.fill", useRoseAccent: true, glassEnabled: false, eyeProtection: false, eyeWarmth: 0.25, themeMode: "dark", darkScheduleEnabled: false)
    ]

    func snapshot() -> AppearanceSnapshot {
        AppearanceSnapshot(
            useRoseAccent: useRoseAccent, glassEnabled: glassEnabled,
            eyeProtection: eyeProtection, eyeWarmth: eyeWarmth,
            themeMode: themeMode, darkScheduleEnabled: darkScheduleEnabled,
            darkScheduleStartMinute: darkScheduleStartMinute, darkScheduleEndMinute: darkScheduleEndMinute
        )
    }

    func restore(_ snapshot: AppearanceSnapshot) {
        useRoseAccent = snapshot.useRoseAccent
        glassEnabled = snapshot.glassEnabled
        eyeProtection = snapshot.eyeProtection
        eyeWarmth = snapshot.eyeWarmth
        themeMode = snapshot.themeMode
        darkScheduleEnabled = snapshot.darkScheduleEnabled
        darkScheduleStartMinute = snapshot.darkScheduleStartMinute
        darkScheduleEndMinute = snapshot.darkScheduleEndMinute
    }

    /// 应用配方并返回应用前快照（无实际变化返回 nil），供撤销使用
    @discardableResult
    func applyRecipe(_ recipe: AppearanceRecipe) -> AppearanceSnapshot? {
        let before = snapshot()
        useRoseAccent = recipe.useRoseAccent
        glassEnabled = recipe.glassEnabled
        eyeProtection = recipe.eyeProtection
        eyeWarmth = recipe.eyeWarmth
        themeMode = recipe.themeMode
        darkScheduleEnabled = recipe.darkScheduleEnabled
        return snapshot() == before ? nil : before
    }

    var accent: Color { useRoseAccent ? BiliPalette.rose : BiliPalette.sky }

    func clearImageCache() {
        guard let caches = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first else { return }
        for item in (try? FileManager.default.contentsOfDirectory(at: caches, includingPropertiesForKeys: nil)) ?? [] {
            try? FileManager.default.removeItem(at: item)
        }
    }

    /// 缓存目录占用（字节）
    var cacheSizeBytes: Int64 {
        guard let caches = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first else { return 0 }
        var total: Int64 = 0
        if let enumerator = FileManager.default.enumerator(at: caches, includingPropertiesForKeys: [.fileSizeKey]) {
            for case let url as URL in enumerator {
                let size = (try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
                total += Int64(size)
            }
        }
        return total
    }

    func clearNetworkCache() {
        URLCache.shared.removeAllCachedResponses()
    }

    func clearTemporaryFiles() {
        let tmp = FileManager.default.temporaryDirectory
        for item in (try? FileManager.default.contentsOfDirectory(at: tmp, includingPropertiesForKeys: nil)) ?? [] {
            try? FileManager.default.removeItem(at: item)
        }
    }
}

struct AppearanceSettingsSheet: View {
    let api: BiliAPI
    let vault: CredentialVault
    @ObservedObject var settings = AppearanceSettings.shared
    @ObservedObject var filterStore = AppearanceSettings.shared.filterStore
    @ObservedObject var displayPrefs = ContentDisplayPreferences.shared
    @ObservedObject var dismissStore = FeedDismissStore.shared
    @ObservedObject var haptics = HapticSettings.shared
    @ObservedObject var incognito = IncognitoSettings.shared
    @ObservedObject var privacyLock = PrivacyLockManager.shared
    @ObservedObject var sleepReminder = SleepReminderSettings.shared
    @ObservedObject var wallpaper = HomeWallpaperStore.shared
    @State private var wallpaperItem: PhotosPickerItem?
    @ObservedObject var tabBar = TabBarSettings.shared
    @ObservedObject var webdavStore = WebDavBackupStore.shared
    @ObservedObject var subtitleDisplay = SubtitleDisplaySettings.shared
    @AppStorage("bilipai.download.wifiOnly") private var downloadWifiOnly = false
    @State private var ruleText = ""
    @State private var status = ""
    @State private var jsName = ""
    @State private var jsScript = ""
    @State private var jsStatus = ""
    @State private var jsPlugins: [String] = JSPluginRuntime.shared.pluginNames
    @State private var recipePreview: AppearanceRecipe?
    @State private var recipeUndo: AppearanceSnapshot?
    @State private var backupFileURL: URL?
    @State private var showShareBackup = false
    @State private var showImportPicker = false
    @State private var pendingBackupData: Data?
    @State private var showRestoreConfirm = false
    @State private var backupStatus = ""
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
                Section("隐私") {
                    Toggle("无痕模式", isOn: $incognito.enabled)
                    Text("开启后不保存播放进度、不上报观看历史、不记录上次播放与搜索历史。")
                        .font(.caption).foregroundStyle(.secondary)
                    Toggle("隐私内容锁定", isOn: $privacyLock.enabled)
                    Text("开启后进入应用或从后台返回时需通过面容 ID / 触控 ID 或锁屏密码解锁。")
                        .font(.caption).foregroundStyle(.secondary)
                }
                Section("外观配方") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(AppearanceSettings.recipes) { recipe in
                                Button { recipePreview = recipe } label: {
                                    VStack(alignment: .leading, spacing: 6) {
                                        Image(systemName: recipe.icon).font(.title3)
                                            .foregroundStyle(recipe.useRoseAccent ? BiliPalette.rose : BiliPalette.sky)
                                        Text(recipe.title).font(.caption.weight(.semibold))
                                        Text(recipe.summary).font(.caption2).foregroundStyle(.secondary).lineLimit(3)
                                    }
                                    .padding(10)
                                    .frame(width: 130, alignment: .leading)
                                    .glassSurface(radius: 12)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.vertical, 2)
                    }
                    if let undo = recipeUndo {
                        Button {
                            settings.restore(undo)
                            recipeUndo = nil
                            status = "已撤销上一次配方"
                        } label: {
                            Label("撤销上一次配方", systemImage: "arrow.uturn.backward")
                        }
                    }
                }
                Section("内容显示") {
                    Toggle("显示 UP 主名称", isOn: $displayPrefs.showUpName)
                    Toggle("显示播放量", isOn: $displayPrefs.showViewCount)
                    Toggle("显示视频时长", isOn: $displayPrefs.showDuration)
                    Toggle("显示 AI 视频总结入口", isOn: $displayPrefs.showAiSummary)
                    Toggle("显示视频笔记区", isOn: $displayPrefs.showVideoNotes)
                    Toggle("显示评论区", isOn: $displayPrefs.showComments)
                    if !dismissStore.hiddenBVids.isEmpty {
                        Button("恢复已隐藏的首页视频（\(dismissStore.hiddenBVids.count)）") {
                            dismissStore.clear()
                            status = "已恢复已隐藏的首页视频"
                        }
                    }
                }
                Section("字幕样式") {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("字幕字号 \(Int(subtitleDisplay.fontScale * 100))%").font(.caption).foregroundStyle(.secondary)
                        Slider(value: $subtitleDisplay.fontScale, in: 0.8...1.6, step: 0.05)
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text("字幕背景不透明度 \(Int(subtitleDisplay.backgroundOpacity * 100))%").font(.caption).foregroundStyle(.secondary)
                        Slider(value: $subtitleDisplay.backgroundOpacity, in: 0.2...0.9, step: 0.05)
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text("字幕延迟 \(String(format: "%.1f", subtitleDisplay.delaySeconds)) 秒").font(.caption).foregroundStyle(.secondary)
                        Slider(value: $subtitleDisplay.delaySeconds, in: -2.0...2.0, step: 0.1)
                    }
                }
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
                    Picker("字体大小", selection: $settings.fontSizePreset) {
                        Text("小").tag("small")
                        Text("标准").tag("standard")
                        Text("大").tag("large")
                        Text("超大").tag("xlarge")
                    }
                    Toggle("主色使用 B 站粉", isOn: $settings.useRoseAccent)
                    Toggle("液态玻璃 / 毛玻璃", isOn: $settings.glassEnabled)
                    Toggle("夜间护眼滤镜", isOn: $settings.eyeProtection)
                    if settings.eyeProtection {
                        Slider(value: $settings.eyeWarmth, in: 0.05...0.6)
                        Text("暖色强度 \(Int(settings.eyeWarmth * 100))%").font(.caption).foregroundStyle(.secondary)
                    }
                }
                Section("首页壁纸") {
                    if let image = wallpaper.image {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(height: 120)
                            .frame(maxWidth: .infinity)
                            .clipped()
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                    PhotosPicker(selection: $wallpaperItem, matching: .images) {
                        Label("选择壁纸图片", systemImage: "photo.on.rectangle")
                    }
                    .onChange(of: wallpaperItem) { _, item in
                        guard let item else { return }
                        Task { @MainActor in
                            if let data = try? await item.loadTransferable(type: Data.self), let image = UIImage(data: data) {
                                wallpaper.setImage(image)
                                wallpaper.enabled = true
                            }
                            wallpaperItem = nil
                        }
                    }
                    Toggle("启用首页壁纸", isOn: $wallpaper.enabled)
                        .disabled(!wallpaper.hasImage)
                    if wallpaper.hasImage {
                        Slider(value: $wallpaper.blurRadius, in: 0...20)
                        Text("模糊强度 \(Int(wallpaper.blurRadius))").font(.caption).foregroundStyle(.secondary)
                        Slider(value: $wallpaper.dimAmount, in: 0...0.75)
                        Text("压暗程度 \(Int(wallpaper.dimAmount * 100))%").font(.caption).foregroundStyle(.secondary)
                        Button(role: .destructive) {
                            wallpaper.removeImage()
                        } label: {
                            Label("移除壁纸", systemImage: "trash")
                        }
                    }
                    Text("壁纸图片仅保存在本机 Documents，模糊/压暗等设置随设置备份恢复，图片文件不随设置备份导出。")
                        .font(.caption).foregroundStyle(.secondary)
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
                Section("底部导航栏") {
                    ForEach(TabBarSettings.allTabs) { tab in
                        Toggle(isOn: Binding(
                            get: { tabBar.isVisible(tab.id) },
                            set: { tabBar.setVisible(tab.id, visible: $0) }
                        )) {
                            Label(tab.title, systemImage: tab.icon)
                        }
                    }
                }
                Section("触感反馈") {
                    Toggle("启用触感反馈", isOn: $haptics.enabled)
                    if haptics.enabled {
                        Toggle("点赞 / 投币 / 收藏", isOn: $haptics.likeEnabled)
                        Toggle("关注 / 取消关注", isOn: $haptics.followEnabled)
                        Toggle("发送弹幕 / 表情", isOn: $haptics.danmakuEnabled)
                    }
                }
                Section("AI 助手") {
                    NavigationLink {
                        AIChatView()
                    } label: {
                        Label("AI 对话", systemImage: "sparkles")
                    }
                    NavigationLink {
                        AISettingsView()
                    } label: {
                        Label("AI 模型设置", systemImage: "gearshape.2")
                    }
                }
                Section("播放与网络") {
                    NavigationLink {
                        PlaybackSettingsView(vault: vault)
                    } label: {
                        Label("播放设置", systemImage: "play.circle")
                    }
                    NavigationLink {
                        PlaybackNetworkSettingsView()
                    } label: {
                        Label("弱网与缓冲", systemImage: "wifi.exclamationmark")
                    }
                }
                Section("系统") {
                    NavigationLink {
                        MessageNotificationSettingsView()
                    } label: {
                        Label("消息通知", systemImage: "bell.badge")
                    }
                    NavigationLink {
                        FilterHistoryView()
                    } label: {
                        Label("过滤记录", systemImage: "line.3.horizontal.decrease.circle")
                    }
                    NavigationLink {
                        BlockedListView()
                    } label: {
                        Label("UP 主黑名单", systemImage: "person.crop.circle.badge.xmark")
                    }
                    NavigationLink {
                        SpacePrivacySettingsView(api: api, vault: vault)
                    } label: {
                        Label("空间隐私设置", systemImage: "eye.slash")
                    }
                    NavigationLink {
                        TipsSettingsView()
                    } label: {
                        Label("使用技巧", systemImage: "lightbulb")
                    }
                    NavigationLink {
                        OpenSourceLicensesView()
                    } label: {
                        Label("开源许可", systemImage: "doc.text")
                    }
                    NavigationLink {
                        DiagnosticsView()
                    } label: {
                        Label("诊断信息", systemImage: "stethoscope")
                    }
                    NavigationLink {
                        PermissionSettingsView()
                    } label: {
                        Label("权限管理", systemImage: "lock.shield")
                    }
                }
                Section("睡眠提醒") {
                    Toggle("深夜睡眠提醒", isOn: $sleepReminder.enabled)
                    if sleepReminder.enabled {
                        Picker("提醒开始时间", selection: $sleepReminder.bedtimeMinutesOfDay) {
                            ForEach(SleepReminderSettings.presets, id: \.0) { item in
                                Text(item.1).tag(item.0)
                            }
                        }
                        Text("在设定时间至次日 05:00 之间进入首页时显示提醒，每晚可点击「今晚不再提醒」关闭。")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                }
                Section("离线下载") {
                    Toggle("仅 Wi-Fi 下载", isOn: $downloadWifiOnly)
                    Text("开启后离线下载只允许通过 Wi-Fi 传输；蜂窝网络下任务会失败，可在连接 Wi-Fi 后继续重试。")
                        .font(.caption).foregroundStyle(.secondary)
                }
                Section("设置备份") {
                    Button {
                        do {
                            backupFileURL = try SettingsBackupManager.exportFile()
                            showShareBackup = true
                            backupStatus = "备份文件已生成"
                            if webdavStore.enabled && !webdavStore.baseUrl.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                let data = try SettingsBackupManager.exportData()
                                let config = webdavStore.config
                                Task { try? await WebDavBackupManager.upload(data: data, config: config) }
                            }
                        } catch {
                            backupStatus = error.localizedDescription
                        }
                    } label: {
                        Label("导出设置备份", systemImage: "square.and.arrow.up")
                    }
                    Button {
                        showImportPicker = true
                    } label: {
                        Label("导入设置备份", systemImage: "square.and.arrow.down")
                    }
                    NavigationLink {
                        WebDavBackupView()
                    } label: {
                        Label("WebDAV 备份", systemImage: "icloud")
                    }
                    if !backupStatus.isEmpty {
                        Text(backupStatus).font(.caption).foregroundStyle(.secondary)
                    }
                }
                Section("存储") {
                    Button("清理图片缓存", role: .destructive) {
                        settings.clearImageCache()
                        status = "缓存已清理"
                    }
                    Button("清理网络缓存") {
                        settings.clearNetworkCache()
                        status = "网络缓存已清理"
                    }
                    Button("清理临时文件", role: .destructive) {
                        settings.clearTemporaryFiles()
                        status = "临时文件已清理"
                    }
                    Text("缓存占用：\(ByteCountFormatter.string(fromByteCount: settings.cacheSizeBytes, countStyle: .file))")
                        .font(.caption).foregroundStyle(.secondary)
                    Button("清除搜索历史") {
                        UserDefaults.standard.removeObject(forKey: "bilipai.search.history")
                        status = "搜索历史已清除"
                    }
                    Button("清除播放进度记忆") {
                        PlaybackProgressStore.shared.clearAll()
                        status = "播放进度已清除"
                    }
                    Button("清除本地草稿", role: .destructive) {
                        let defaults = UserDefaults.standard
                        for key in defaults.dictionaryRepresentation().keys where key == "bilipai.dynamic.draft" || key.hasPrefix("bilipai.comment.draft.") || key.hasPrefix("bilipai.im.draft.") {
                            defaults.removeObject(forKey: key)
                        }
                        status = "本地草稿已清除"
                    }
                }
            }
            .navigationTitle("外观与插件规则")
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("完成") { dismiss() } } }
            .sheet(item: $recipePreview) { recipe in
                AppearanceRecipePreviewSheet(recipe: recipe, settings: settings) { snapshot in
                    recipeUndo = snapshot
                    status = snapshot == nil ? "当前外观已符合「\(recipe.title)」" : "已应用配方「\(recipe.title)」"
                }
            }
            .sheet(isPresented: $showShareBackup) {
                if let backupFileURL { ShareSheet(items: [backupFileURL]) }
            }
            .fileImporter(isPresented: $showImportPicker, allowedContentTypes: [.json]) { result in
                switch result {
                case .success(let url):
                    let accessing = url.startAccessingSecurityScopedResource()
                    defer { if accessing { url.stopAccessingSecurityScopedResource() } }
                    if let data = try? Data(contentsOf: url) {
                        pendingBackupData = data
                        showRestoreConfirm = true
                    } else {
                        backupStatus = "无法读取备份文件"
                    }
                case .failure(let error):
                    backupStatus = error.localizedDescription
                }
            }
            .alert("恢复设置备份？", isPresented: $showRestoreConfirm) {
                Button("恢复", role: .destructive) {
                    guard let data = pendingBackupData else { return }
                    do {
                        let count = try SettingsBackupManager.restore(data)
                        backupStatus = "已恢复 \(count) 项设置"
                    } catch {
                        backupStatus = error.localizedDescription
                    }
                    pendingBackupData = nil
                }
                Button("取消", role: .cancel) { pendingBackupData = nil }
            } message: {
                Text("将覆盖当前外观、播放、弹幕与过滤规则等本地设置，登录态与账号资料不受影响。")
            }
        }
    }
}