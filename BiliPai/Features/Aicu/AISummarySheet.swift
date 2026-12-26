import SwiftUI

@MainActor
final class AISummaryModel: ObservableObject {
    @Published private(set) var result: AISummaryModelResult?
    @Published private(set) var loading = false
    @Published private(set) var errorMessage: String?
    private let api: BiliAPI
    private let bvid: String
    private let cid: Int
    private let upMid: Int

    init(api: BiliAPI, bvid: String, cid: Int, upMid: Int) {
        self.api = api
        self.bvid = bvid
        self.cid = cid
        self.upMid = upMid
    }

    func load() async {
        guard cid > 0 else { errorMessage = "缺少视频 CID"; return }
        loading = true
        errorMessage = nil
        do { result = try await api.videoSummary(bvid: bvid, cid: cid, upMid: upMid) }
        catch { errorMessage = error.localizedDescription }
        loading = false
    }
}

struct AISummarySheet: View {
    @StateObject private var model: AISummaryModel
    let title: String
    @Environment(\.dismiss) private var dismiss

    init(api: BiliAPI, bvid: String, cid: Int, upMid: Int, title: String) {
        self.title = title
        _model = StateObject(wrappedValue: AISummaryModel(api: api, bvid: bvid, cid: cid, upMid: upMid))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                if model.loading && model.result == nil {
                    VStack(spacing: 12) {
                        ProgressView().tint(BiliPalette.rose)
                        Text("正在生成 AI 视频总结…").font(.footnote).foregroundStyle(.secondary)
                    }
                    .padding(.top, 80)
                } else if let error = model.errorMessage {
                    FeedStateView(message: error) { Task { await model.load() } }
                } else if let result = model.result {
                    VStack(alignment: .leading, spacing: 16) {
                        Text(title).font(.headline).lineLimit(2)
                        if let summary = result.summary, !summary.isEmpty {
                            VStack(alignment: .leading, spacing: 6) {
                                Label("内容总结", systemImage: "sparkles").font(.subheadline.weight(.bold)).foregroundStyle(BiliPalette.rose)
                                Text(summary).font(.subheadline).lineSpacing(4)
                            }
                            .padding(14)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .glassSurface(radius: 16)
                        }
                        if let outline = result.outline, !outline.isEmpty {
                            Text("分段大纲").font(.subheadline.weight(.bold))
                            ForEach(outline) { section in
                                VStack(alignment: .leading, spacing: 8) {
                                    Text(section.title ?? "").font(.footnote.weight(.semibold)).foregroundStyle(BiliPalette.sky)
                                    ForEach(section.part_outline ?? []) { part in
                                        HStack(alignment: .top, spacing: 8) {
                                            Text(Self.timeText(part.timestamp?.value ?? 0))
                                                .font(.caption2.monospacedDigit())
                                                .foregroundStyle(BiliPalette.rose)
                                                .frame(width: 44, alignment: .leading)
                                            Text(part.content ?? "").font(.footnote)
                                        }
                                    }
                                }
                                .padding(12)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .glassSurface(radius: 14)
                            }
                        }
                        Text("AI 总结由 B 站服务端生成，仅供参考").font(.caption2).foregroundStyle(.secondary)
                    }
                    .padding(16)
                }
            }
            .navigationTitle("AI 视频总结")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("完成") { dismiss() } } }
            .task { await model.load() }
        }
    }

    private static func timeText(_ seconds: Int) -> String {
        String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }
}