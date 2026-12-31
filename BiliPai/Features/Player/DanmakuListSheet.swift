import SwiftUI

/// 弹幕列表面板：按时间排序展示当前视频已加载弹幕，支持搜索与点击跳转播放位置
struct DanmakuListSheet: View {
    let items: [DanmakuItem]
    let onSeek: (TimeInterval) -> Void
    @State private var query = ""
    @Environment(\.dismiss) private var dismiss

    private var filtered: [DanmakuItem] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return items }
        return items.filter { $0.content.localizedCaseInsensitiveContains(q) }
    }

    var body: some View {
        NavigationStack {
            List(filtered) { item in
                Button {
                    onSeek(Double(item.progress) / 1000.0)
                    dismiss()
                } label: {
                    HStack(alignment: .top, spacing: 10) {
                        Text(Self.timeText(item.progress))
                            .font(.caption2.monospacedDigit())
                            .foregroundStyle(BiliPalette.rose)
                            .frame(width: 44, alignment: .leading)
                        Text(item.content).font(.footnote).foregroundStyle(.primary)
                        Spacer(minLength: 0)
                        if item.mode == 5 || item.mode == 4 {
                            Text(item.mode == 5 ? "顶" : "底").font(.caption2).foregroundStyle(.secondary)
                        }
                    }
                }
                .buttonStyle(.plain)
            }
            .navigationTitle("弹幕列表 · \(filtered.count)")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $query, prompt: "搜索弹幕")
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("完成") { dismiss() } } }
        }
    }

    private static func timeText(_ ms: Int) -> String {
        let total = max(0, ms / 1000)
        if total >= 3600 { return String(format: "%d:%02d:%02d", total / 3600, (total % 3600) / 60, total % 60) }
        return String(format: "%02d:%02d", total / 60, total % 60)
    }
}
