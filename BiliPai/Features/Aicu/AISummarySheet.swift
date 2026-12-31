import SwiftUI
import UIKit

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
    private let api: BiliAPI
    private let aid: Int
    private let cid: Int
    @State private var showNoteEditor = false
    @State private var savedNoteHint: String?
    @State private var copiedHint: String?
    @Environment(\.dismiss) private var dismiss

    init(api: BiliAPI, bvid: String, cid: Int, upMid: Int, aid: Int, title: String) {
        self.title = title
        self.api = api
        self.aid = aid
        self.cid = cid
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
                                    ForEach(section.partOutline ?? []) { part in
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
                        Button { showNoteEditor = true } label: {
                            Label("保存为私有笔记", systemImage: "note.text.badge.plus")
                                .font(.subheadline.weight(.semibold))
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(BiliPalette.rose)
                        if let savedNoteHint {
                            Text(savedNoteHint).font(.caption).foregroundStyle(BiliPalette.rose)
                        }
                        Button {
                            UIPasteboard.general.string = Self.summaryText(result: result, title: title)
                            copiedHint = "已复制 AI 总结"
                        } label: {
                            Label("复制总结内容", systemImage: "doc.on.doc").font(.footnote.weight(.semibold)).frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered).tint(BiliPalette.sky)
                        if let copiedHint {
                            Text(copiedHint).font(.caption).foregroundStyle(BiliPalette.sky)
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
            .sheet(isPresented: $showNoteEditor) { noteEditorSheet }
        }
    }

    @ViewBuilder
    private var noteEditorSheet: some View {
        if let result = model.result {
            let draft = Self.makeNoteDraft(result: result, cid: cid, videoTitle: title)
            VideoNoteEditorSheet(
                api: api, aid: aid, noteId: nil,
                initialTitle: draft.title, initialBlocks: draft.blocks,
                cid: cid, pageIndex: 0, cidCount: 1
            ) { _ in
                savedNoteHint = "已保存到视频笔记（我的笔记）"
            }
        }
    }

    /// 对齐上游 AiSummaryNoteDraftPolicy：AI 标题 + 总结正文 + 大纲/子节点时间戳与正文
    private static func makeNoteDraft(result: AISummaryModelResult, cid: Int, videoTitle: String) -> (title: String, blocks: [VideoNoteBlock]) {
        var blocks: [VideoNoteBlock] = []
        let bold = VideoNoteTextStyle(bold: true)
        blocks.append(.text("AI 总结\n", bold))
        if let summary = result.summary?.trimmingCharacters(in: .whitespacesAndNewlines), !summary.isEmpty {
            blocks.append(.text(summary + "\n\n", VideoNoteTextStyle()))
        }
        for outline in result.outline ?? [] {
            let seconds = outline.timestamp?.value ?? 0
            blocks.append(.timestamp(seconds: seconds, cid: cid, index: 0, cidCount: 1, label: VideoNoteContentCodec.formatTimestamp(seconds)))
            blocks.append(.text(" \(outline.title ?? "")\n", bold))
            for part in outline.partOutline ?? [] {
                let t = part.timestamp?.value ?? 0
                blocks.append(.timestamp(seconds: t, cid: cid, index: 0, cidCount: 1, label: VideoNoteContentCodec.formatTimestamp(t)))
                blocks.append(.text(" \(part.content ?? "")\n", VideoNoteTextStyle()))
            }
        }
        let base = videoTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        let noteTitle = base.isEmpty ? "视频笔记 · AI 总结" : "\(base) · AI 总结"
        return (noteTitle, blocks)
    }

    private static func summaryText(result: AISummaryModelResult, title: String) -> String {
        var lines = ["《\(title)》 AI 视频总结"]
        if let summary = result.summary?.trimmingCharacters(in: .whitespacesAndNewlines), !summary.isEmpty {
            lines.append(summary)
        }
        for section in result.outline ?? [] {
            lines.append("\n【\(section.title ?? "段落")】")
            for part in section.partOutline ?? [] {
                lines.append("\(timeText(part.timestamp?.value ?? 0)) \(part.content ?? "")")
            }
        }
        return lines.joined(separator: "\n")
    }

    private static func timeText(_ seconds: Int) -> String {
        String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }
}