import SwiftUI
import Foundation

/// 弹幕列表面板：按时间排序展示当前视频已加载弹幕，支持搜索与点击跳转播放位置
struct DanmakuListSheet: View {
    let items: [DanmakuItem]
    let cid: Int
    let title: String
    let onSeek: (TimeInterval) -> Void
    @State private var query = ""
    @State private var exportURL: URL?
    @State private var showShare = false
    @State private var exportError: String?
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
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Menu {
                        Button("导出 XML") { exportDanmaku(.xml) }
                        Button("导出 ASS") { exportDanmaku(.ass) }
                    } label: {
                        Image(systemName: "square.and.arrow.up")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) { Button("完成") { dismiss() } }
            }
            .sheet(isPresented: $showShare) {
                if let exportURL { ShareSheet(items: [exportURL]) }
            }
            .alert("导出失败", isPresented: Binding(
                get: { exportError != nil },
                set: { if !$0 { exportError = nil } }
            )) {
                Button("好", role: .cancel) { exportError = nil }
            } message: {
                Text(exportError ?? "")
            }
        }
    }

    private func exportDanmaku(_ format: DanmakuExportFormat) {
        let content: String
        switch format {
        case .xml: content = DanmakuExportCodec.encodeXML(cid: cid, items: items)
        case .ass: content = DanmakuExportCodec.encodeASS(title: title, items: items)
        }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("danmaku-\(cid).\(format.fileExtension)")
        do {
            try content.write(to: url, atomically: true, encoding: .utf8)
            exportURL = url
            showShare = true
        } catch {
            exportError = error.localizedDescription
        }
    }

    private static func timeText(_ ms: Int) -> String {
        let total = max(0, ms / 1000)
        if total >= 3600 { return String(format: "%d:%02d:%02d", total / 3600, (total % 3600) / 60, total % 60) }
        return String(format: "%02d:%02d", total / 60, total % 60)
    }
}
