import SwiftUI

/// 弹幕关键词屏蔽设置页
struct DanmakuFilterSettingsView: View {
    @StateObject private var store = DanmakuFilterStore.shared
    @State private var draft = ""

    var body: some View {
        Form {
            Section("总开关") {
                Toggle("启用弹幕关键词屏蔽", isOn: $store.enabled)
            }
            Section("添加屏蔽词") {
                HStack {
                    TextField("输入关键词（不区分大小写）", text: $draft)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    Button("添加") {
                        if store.add(draft) { draft = "" }
                    }
                    .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            Section("已添加屏蔽词 \(store.keywords.count)") {
                if store.keywords.isEmpty {
                    Text("暂无屏蔽词").font(.caption).foregroundStyle(.secondary)
                } else {
                    ForEach(store.keywords, id: \.self) { keyword in
                        HStack {
                            Text(keyword).font(.subheadline)
                            Spacer()
                            Button(role: .destructive) { store.remove(keyword) } label: {
                                Image(systemName: "trash")
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            Section {
                Text("关键词同时作用于视频弹幕与直播间弹幕，命中任一关键词的弹幕将被隐藏；与 JS 插件弹幕过滤叠加生效。")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
        .navigationTitle("弹幕关键词屏蔽")
        .navigationBarTitleDisplayMode(.inline)
    }
}