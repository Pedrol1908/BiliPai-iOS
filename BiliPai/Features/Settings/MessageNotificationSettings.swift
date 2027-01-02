import SwiftUI
import UIKit
import UserNotifications

/// 消息通知设置（适配上游 MessageNotificationSettingsScreen）
@MainActor
final class NotificationSettingsStore: ObservableObject {
    static let shared = NotificationSettingsStore()
    @Published var enabled: Bool { didSet { UserDefaults.standard.set(enabled, forKey: "bilipai.notify.enabled") } }
    @Published var foregroundToast: Bool { didSet { UserDefaults.standard.set(foregroundToast, forKey: "bilipai.notify.foreground") } }
    @Published var mode: String { didSet { UserDefaults.standard.set(mode, forKey: "bilipai.notify.mode") } }
    @Published var privateMessage: Bool { didSet { UserDefaults.standard.set(privateMessage, forKey: "bilipai.notify.private") } }
    @Published var replies: Bool { didSet { UserDefaults.standard.set(replies, forKey: "bilipai.notify.replies") } }
    @Published var atMe: Bool { didSet { UserDefaults.standard.set(atMe, forKey: "bilipai.notify.at") } }
    @Published var likes: Bool { didSet { UserDefaults.standard.set(likes, forKey: "bilipai.notify.likes") } }
    @Published var system: Bool { didSet { UserDefaults.standard.set(system, forKey: "bilipai.notify.system") } }
    @Published var dynamic: Bool { didSet { UserDefaults.standard.set(dynamic, forKey: "bilipai.notify.dynamic") } }
    @Published var liveUpdate: Bool { didSet { UserDefaults.standard.set(liveUpdate, forKey: "bilipai.notify.live") } }

    private init() {
        let u = UserDefaults.standard
        enabled = u.object(forKey: "bilipai.notify.enabled") as? Bool ?? false
        foregroundToast = u.object(forKey: "bilipai.notify.foreground") as? Bool ?? true
        mode = u.string(forKey: "bilipai.notify.mode") ?? "timely"
        privateMessage = u.object(forKey: "bilipai.notify.private") as? Bool ?? true
        replies = u.object(forKey: "bilipai.notify.replies") as? Bool ?? true
        atMe = u.object(forKey: "bilipai.notify.at") as? Bool ?? true
        likes = u.object(forKey: "bilipai.notify.likes") as? Bool ?? true
        system = u.object(forKey: "bilipai.notify.system") as? Bool ?? true
        dynamic = u.object(forKey: "bilipai.notify.dynamic") as? Bool ?? true
        liveUpdate = u.object(forKey: "bilipai.notify.live") as? Bool ?? false
        _ = NotificationCenter.default.addObserver(forName: .settingsBackupRestored, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in self?.reload() }
        }
    }

    /// 通知模式归一（沿用设置页 "timely"/"batch" 文案，映射到策略层 `MessageNotificationModeSpec`）。
    var resolvedModeSpec: MessageNotificationModeSpec {
        switch mode {
        case "timely": return resolveMessageNotificationModeSpec(raw: MessageNotificationModeSpec.moreTimely.rawValue)
        case "batch": return resolveMessageNotificationModeSpec(raw: MessageNotificationModeSpec.powerSaving.rawValue)
        default: return resolveMessageNotificationModeSpec(raw: mode)
        }
    }

    func reload() {
        let u = UserDefaults.standard
        enabled = u.object(forKey: "bilipai.notify.enabled") as? Bool ?? false
        foregroundToast = u.object(forKey: "bilipai.notify.foreground") as? Bool ?? true
        mode = u.string(forKey: "bilipai.notify.mode") ?? "timely"
        privateMessage = u.object(forKey: "bilipai.notify.private") as? Bool ?? true
        replies = u.object(forKey: "bilipai.notify.replies") as? Bool ?? true
        atMe = u.object(forKey: "bilipai.notify.at") as? Bool ?? true
        likes = u.object(forKey: "bilipai.notify.likes") as? Bool ?? true
        system = u.object(forKey: "bilipai.notify.system") as? Bool ?? true
        dynamic = u.object(forKey: "bilipai.notify.dynamic") as? Bool ?? true
        liveUpdate = u.object(forKey: "bilipai.notify.live") as? Bool ?? false
    }
}

struct MessageNotificationSettingsView: View {
    @ObservedObject private var store = NotificationSettingsStore.shared
    @State private var authStatus: UNAuthorizationStatus = .notDetermined
    @State private var statusHint: String?

    var body: some View {
        Form {
            Section("通知权限") {
                HStack {
                    Label("系统通知权限", systemImage: "bell.badge")
                    Spacer()
                    Text(statusText).font(.subheadline).foregroundStyle(.secondary)
                }
                if authStatus == .notDetermined {
                    Button("请求通知权限") { Task { await requestPermission() } }
                } else if shouldOpenSystemNotificationSettingsSpec(permissionRowClick: authStatus == .denied) {
                    Button("前往系统设置开启") {
                        if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
                    }
                }
                if let statusHint { Text(statusHint).font(.caption).foregroundStyle(BiliPalette.rose) }
                Text("iOS 需获得系统通知授权后才能接收私信、回复、@ 提醒与直播开播通知。")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Section("后台通知") {
                Toggle("启用消息通知", isOn: $store.enabled)
                Toggle("前台消息提示", isOn: $store.foregroundToast).disabled(!store.enabled)
                Picker("通知模式", selection: $store.mode) {
                    Text("及时通知").tag("timely")
                    Text("定时汇总").tag("batch")
                }
                .pickerStyle(.segmented)
                .disabled(!store.enabled)
                Text(store.resolvedModeSpec == .powerSaving ? "定时汇总：集中推送未读消息摘要。" : "及时通知：收到消息后尽快提醒。")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Section("通知范围") {
                Toggle("私信", isOn: $store.privateMessage).disabled(!store.enabled)
                Toggle("回复我的", isOn: $store.replies).disabled(!store.enabled)
                Toggle("@ 我的", isOn: $store.atMe).disabled(!store.enabled)
                Toggle("收到的赞", isOn: $store.likes).disabled(!store.enabled)
                Toggle("系统通知", isOn: $store.system).disabled(!store.enabled)
                Toggle("动态更新", isOn: $store.dynamic).disabled(!store.enabled)
                Toggle("直播开播提醒", isOn: $store.liveUpdate).disabled(!store.enabled)
            }
        }
        .navigationTitle("消息通知")
        .navigationBarTitleDisplayMode(.inline)
        .task { await refreshStatus() }
    }

    private var statusText: String {
        switch authStatus {
        case .authorized: return "已授权"
        case .provisional: return "临时授权"
        case .ephemeral: return "临时授权"
        case .denied: return "已拒绝"
        case .notDetermined: return "未请求"
        @unknown default: return "未知"
        }
    }

    private func refreshStatus() async {
        let status: UNAuthorizationStatus = await withCheckedContinuation { continuation in
            UNUserNotificationCenter.current().getNotificationSettings { settings in
                continuation.resume(returning: settings.authorizationStatus)
            }
        }
        authStatus = status
    }

    private func requestPermission() async {
        let granted: Bool = await withCheckedContinuation { continuation in
            UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { ok, _ in
                continuation.resume(returning: ok)
            }
        }
        await refreshStatus()
        statusHint = granted ? "通知权限已开启" : "未获得通知权限，可在系统设置中开启"
    }
}