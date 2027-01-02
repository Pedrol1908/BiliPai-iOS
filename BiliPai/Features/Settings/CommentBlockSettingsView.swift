import SwiftUI

/// 评论本地屏蔽设置页（适配上游 CommentBlockPreference / CommentBlockRules）
struct CommentBlockSettingsView: View {
    @ObservedObject var vault: CredentialVault
    @StateObject private var store = CommentBlockStore.shared
    @State private var editingType: CommentBlockRuleType = .keyword
    @State private var draft = ""
    @State private var hint: String?

    /// 把页面状态归一为上游 `CommentBlockPreferenceSpec`（等级 0/1..10、@ 策略、规则统计与启用判定）。
    private var preferenceSpec: CommentBlockPreferenceSpec {
        let level = store.maxBlockedLevel <= 0 ? COMMENT_BLOCK_LEVEL_OFF : resolveCommentBlockLevelIncrease(current: store.maxBlockedLevel, delta: 0)
        let ruleCount = CommentBlockRuleType.allCases.reduce(0) { $0 + store.entries(for: $1).count }
        return resolveCommentBlockPreferenceSpec(level: level, mentionMode: String(store.mentionMode), ruleType: editingType.title, ruleCount: ruleCount)
    }

    var body: some View {
        Form {
            Section("总开关") {
                Toggle("启用评论本地屏蔽", isOn: $store.enabled)
                Toggle("屏蔽带货评论", isOn: $store.blockGoodsReply)
                Toggle("屏蔽重复刷屏评论", isOn: $store.blockRepeatedReplies)
                Text("同一评论区相似长评论（≥24 字）在 15 分钟内由 3 位以上作者发布时隐藏。")
                    .font(.caption).foregroundStyle(.secondary)
                Toggle("点赞成功时显示提示", isOn: $vault.likeFeedbackBannerEnabled)
                Toggle("屏蔽 AI 回复账号", isOn: $store.blockAiReplies)
                Text("依据昵称/正文中 AI、机器人、桌宠等身份线索与自动化回复特征综合评分，达到阈值时隐藏该账号评论。")
                    .font(.caption).foregroundStyle(.secondary)
                Picker("作者等级屏蔽", selection: $store.maxBlockedLevel) {
                    Text("关闭").tag(-1)
                    ForEach(0...6, id: \.self) { level in
                        Text("LV\(level) 及以下").tag(level)
                    }
                }
                Toggle("屏蔽纯表情/符号评论", isOn: $store.pureEmotionOnly)
                Picker("@ 提及模式", selection: $store.mentionMode) {
                    Text("不按 @ 屏蔽").tag(0)
                    Text("仅纯 @ 评论").tag(1)
                    Text("@ 两人及以上").tag(2)
                    Text("任意 @ 提及").tag(3)
                }
            }
            Section("添加规则") {
                Picker("规则类型", selection: $editingType) {
                    ForEach(CommentBlockRuleType.allCases) { type in
                        Text(type.title).tag(type)
                    }
                }
                TextField(editingType.placeholder, text: $draft)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                Button("添加规则") {
                    if store.add(draft, type: editingType) {
                        draft = ""
                        hint = "已添加"
                    } else {
                        hint = "规则格式无效"
                    }
                }
                .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                if let hint {
                    Text(hint).font(.caption).foregroundStyle(.secondary)
                }
            }
            ForEach(CommentBlockRuleType.allCases) { type in
                Section(type.title) {
                    let entries = store.entries(for: type)
                    if entries.isEmpty {
                        Text("暂无规则").font(.caption).foregroundStyle(.secondary)
                    } else {
                        ForEach(entries, id: \.self) { entry in
                            HStack {
                                Text(entry).font(.subheadline)
                                Spacer()
                                Button(role: .destructive) {
                                    store.remove(entry, type: type)
                                } label: {
                                    Image(systemName: "trash")
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }
            Section {
                Text(preferenceSpec.isEnabled ? "规则仅在本机生效，用于过滤评论列表与楼中楼；与 JS 插件过滤同时生效。" : "当前未启用任何屏蔽条件（等级屏蔽关闭且规则为空）。")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
        .navigationTitle("评论本地屏蔽")
        .navigationBarTitleDisplayMode(.inline)
    }
}