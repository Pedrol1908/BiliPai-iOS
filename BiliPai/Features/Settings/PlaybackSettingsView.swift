import SwiftUI

/// 播放设置（适配上游 PlaybackSettingsScreen 的常用播放行为选项）
struct PlaybackSettingsView: View {
    @ObservedObject var vault: CredentialVault
    @ObservedObject private var speedStore = SpeedOptionsStore.shared

    private var speedChoices: [Double] {
        var list = speedStore.options
        if !list.contains(where: { abs($0 - vault.defaultRate) < 0.001 }) { list.append(vault.defaultRate); list.sort() }
        return list
    }

    var body: some View {
        Form {
            Section("清晰度与倍速") {
                Picker("默认清晰度", selection: $vault.preferredQuality) {
                    Text("1080P+（112）").tag(112)
                    Text("1080P（80）").tag(80)
                    Text("720P（64）").tag(64)
                    Text("480P（32）").tag(32)
                }
                Picker("默认倍速", selection: $vault.defaultRate) {
                    ForEach(speedChoices, id: \.self) { rate in
                        Text(String(format: "%.2gx", rate)).tag(rate)
                    }
                }
                Text("默认倍速选项来自「倍速菜单管理」，可在个人页的速度设置中增删。")
                    .font(.caption).foregroundStyle(.secondary)
                Toggle("优先使用最高可用清晰度", isOn: $vault.autoHighestQuality)
                Toggle("记住上次播放倍速", isOn: $vault.rememberLastRate)
            }
            Section("播放行为") {
                Toggle("打开视频自动播放", isOn: $vault.autoPlayOnOpen)
                Toggle("自动连播下一P", isOn: $vault.autoPlayNext)
                Toggle("后台播放", isOn: $vault.backgroundPlayback)
                Toggle("长按画面 2 倍速", isOn: $vault.longPressSpeed)
                Toggle("双击左右快进 / 快退 10 秒", isOn: $vault.doubleTapSeekEnabled)
                Toggle("上下滑动调亮度 / 音量", isOn: $vault.verticalGestureEnabled)
                Toggle("首页显示继续播放卡片", isOn: $vault.startupAutoPlay)
                Toggle("详情页显示相关推荐", isOn: $vault.showDetailRelatedVideos)
            }
            Section("弹幕显示") {
                Toggle("显示视频弹幕", isOn: $vault.danmakuEnabled)
                Toggle("允许滚动弹幕", isOn: $vault.danmakuAllowScroll)
                Toggle("允许顶部弹幕", isOn: $vault.danmakuAllowTop)
                Toggle("允许底部弹幕", isOn: $vault.danmakuAllowBottom)
                Toggle("允许彩色弹幕", isOn: $vault.danmakuAllowColorful)
                Toggle("允许特殊弹幕", isOn: $vault.danmakuAllowSpecial)
                Toggle("合并重复弹幕", isOn: $vault.danmakuMergeDuplicates)
                Toggle("大量弹幕模式", isOn: $vault.danmakuMassiveMode)
                Slider(value: $vault.danmakuOpacity, in: 0.2...1.0)
                Text("弹幕不透明度 \(Int(vault.danmakuOpacity * 100))%").font(.caption).foregroundStyle(.secondary)
                Slider(value: $vault.danmakuFontScale, in: 0.6...1.6)
                Text("弹幕字号缩放 \(Int(vault.danmakuFontScale * 100))%").font(.caption).foregroundStyle(.secondary)
                Slider(value: $vault.danmakuSpeed, in: 0.5...2.0)
                Text("弹幕速度 \(String(format: "%.1fx", vault.danmakuSpeed))").font(.caption).foregroundStyle(.secondary)
                Slider(value: $vault.danmakuDisplayArea, in: 0.2...1.0)
                Text("弹幕显示区域 \(Int(vault.danmakuDisplayArea * 100))%").font(.caption).foregroundStyle(.secondary)
                Slider(value: $vault.danmakuLineHeight, in: 1.0...2.0)
                Text("弹幕行高 \(String(format: "%.1f", vault.danmakuLineHeight))").font(.caption).foregroundStyle(.secondary)
                Slider(value: $vault.danmakuStaticDuration, in: 2.0...8.0)
                Text("静止弹幕显示 \(String(format: "%.1f", vault.danmakuStaticDuration)) 秒").font(.caption).foregroundStyle(.secondary)
            }
            Section("续播与听视频") {
                Toggle("听视频自动续播", isOn: $vault.listenAutoResume)
                Toggle("恢复播放时显示续播提示", isOn: $vault.showResumeNotice)
                Toggle("暂停时渐隐音量", isOn: $vault.sleepFadeEnabled)
                Stepper("渐隐时长 \(vault.sleepFadeDuration) 秒", value: $vault.sleepFadeDuration, in: 0...30)
                Toggle("音频焦点管理", isOn: $vault.audioFocusEnabled)
            }
            Section("说明") {
                Text("这些设置保存于本机登录配置中，登录后立即生效；打开视频时自动播放、后台播放与连播行为按当前开关执行。")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
        .navigationTitle(resolvePlaybackSettingsScreenSpecPageInfo(.playback).defaultTitle)
        .navigationBarTitleDisplayMode(.inline)
        .accessibilityIdentifier(resolvePlaybackSettingsScreenSpecMiniPlayerGroupItemKey(.background))
    }
}