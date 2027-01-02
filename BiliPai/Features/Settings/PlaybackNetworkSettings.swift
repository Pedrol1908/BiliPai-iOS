import SwiftUI

/// 播放与网络设置（上游 PlaybackNetworkSettingsScreen：弹性缓冲 / 弱网提示）
@MainActor
final class PlaybackNetworkSettings: ObservableObject {
    static let shared = PlaybackNetworkSettings()
    @Published var resilientBuffer: Bool { didSet { UserDefaults.standard.set(resilientBuffer, forKey: "bilipai.playback.resilientBuffer") } }
    @Published var weakNetworkPrompt: Bool { didSet { UserDefaults.standard.set(weakNetworkPrompt, forKey: "bilipai.playback.weakPrompt") } }

    private init() {
        let u = UserDefaults.standard
        resilientBuffer = u.object(forKey: "bilipai.playback.resilientBuffer") as? Bool ?? PLAYBACK_NETWORK_DEFAULT_RESILIENT_BUFFER
        weakNetworkPrompt = u.object(forKey: "bilipai.playback.weakPrompt") as? Bool ?? resolvePlaybackNetworkWeakPromptDefaultSpec()
        _ = NotificationCenter.default.addObserver(forName: .settingsBackupRestored, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in self?.reload() }
        }
    }

    func reload() {
        let u = UserDefaults.standard
        resilientBuffer = u.object(forKey: "bilipai.playback.resilientBuffer") as? Bool ?? true
        weakNetworkPrompt = u.object(forKey: "bilipai.playback.weakPrompt") as? Bool ?? true
    }
}

struct PlaybackNetworkSettingsView: View {
    @ObservedObject private var settings = PlaybackNetworkSettings.shared

    var body: some View {
        Form {
            Section("弱网与缓冲") {
                Toggle("弹性视频缓冲", isOn: $settings.resilientBuffer)
                Text("开启后为视频轨与音频轨预留更长前向缓冲，降低网络抖动导致的卡顿。")
                    .font(.caption).foregroundStyle(.secondary)
                Toggle("弱网缓冲提示", isOn: $settings.weakNetworkPrompt)
                Text("播放卡顿缓冲时在画面顶部显示提示。")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Section("说明") {
                Text("缓冲策略在播放器下次加载视频时生效；弱网提示即时生效。")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
        .navigationTitle("播放与网络")
        .navigationBarTitleDisplayMode(.inline)
    }
}