import SwiftUI

/// 直播弹幕显示设置弹窗（字号/不透明度/显示行数）
struct LiveDanmakuSettingsSheet: View {
    @ObservedObject var settings = LiveDanmakuDisplaySettings.shared
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("显示") {
                    Toggle("显示直播弹幕", isOn: $settings.showDanmaku)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("字号 \(Int(settings.fontScale * 100))%").font(.caption).foregroundStyle(.secondary)
                        Slider(value: $settings.fontScale, in: 0.8...1.6, step: 0.05)
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text("不透明度 \(Int(settings.opacity * 100))%").font(.caption).foregroundStyle(.secondary)
                        Slider(value: $settings.opacity, in: 0.3...1.0, step: 0.05)
                    }
                    Stepper("显示行数：\(settings.maxLines)", value: $settings.maxLines, in: 3...10)
                }
                Section("过滤") {
                    NavigationLink {
                        DanmakuFilterSettingsView()
                    } label: {
                        Label("弹幕关键词屏蔽", systemImage: "text.badge.xmark")
                    }
                }
                Section {
                    Button("恢复默认") {
                        settings.showDanmaku = true
                        settings.fontScale = 1.0
                        settings.opacity = 0.85
                        settings.maxLines = 5
                    }
                }
            }
            .navigationTitle("弹幕显示设置")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("完成") { dismiss() } } }
        }
    }
}
