import SwiftUI

struct PrivateVideoNoteEntry: Identifiable {
    let id: String
    let noteId: String
    let title: String
    let summary: String
    let document: VideoNoteDocument
}

@MainActor
final class PrivateVideoNotesModel: ObservableObject {
    @Published private(set) var entries: [PrivateVideoNoteEntry] = []
    @Published private(set) var loading = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var forbid = false
    private let api: BiliAPI
    let aid: Int

    init(api: BiliAPI, aid: Int) { self.api = api; self.aid = aid }

    func load() async {
        guard aid > 0 else { errorMessage = "缺少视频 aid"; return }
        loading = true
        errorMessage = nil
        do {
            forbid = (try? await api.videoNoteForbid(aid: aid)) ?? false
            let ids = try await api.privateVideoNoteIds(aid: aid)
            var loaded: [PrivateVideoNoteEntry] = []
            for id in ids {
                if let info = try? await api.privateVideoNoteInfo(aid: aid, noteId: id) {
                    let doc = VideoNoteContentCodec.decode(title: info.title ?? "", content: info.content ?? "")
                    loaded.append(PrivateVideoNoteEntry(
                        id: id, noteId: id,
                        title: doc.title.isEmpty ? "未命名笔记" : doc.title,
                        summary: info.summary ?? "",
                        document: doc
                    ))
                }
            }
            entries = loaded
        } catch {
            errorMessage = error.localizedDescription
        }
        loading = false
    }

    func delete(_ entry: PrivateVideoNoteEntry) async {
        do {
            try await api.deletePrivateVideoNote(aid: aid, noteId: entry.noteId)
            entries.removeAll { $0.id == entry.id }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

/// 私有视频笔记列表（适配上游 VideoNoteRepository 私有笔记 CRUD）
struct PrivateVideoNotesSheet: View {
    let api: BiliAPI
    let aid: Int
    let bvid: String?
    let videoTitle: String?
    @StateObject private var model: PrivateVideoNotesModel
    @State private var editing: PrivateVideoNoteEntry?
    @State private var sharingEntry: PrivateVideoNoteEntry?
    @State private var creating = false
    @Environment(\.dismiss) private var dismiss

    init(api: BiliAPI, aid: Int, bvid: String? = nil, videoTitle: String? = nil) {
        self.api = api
        self.aid = aid
        self.bvid = bvid
        self.videoTitle = videoTitle
        _model = StateObject(wrappedValue: PrivateVideoNotesModel(api: api, aid: aid))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 10) {
                    if model.forbid {
                        Text("当前视频不支持笔记入口").font(.caption).foregroundStyle(.orange).padding(.top, 8)
                    }
                    if model.loading && model.entries.isEmpty {
                        ProgressView().tint(BiliPalette.rose).padding(.top, 60)
                    } else if let error = model.errorMessage, model.entries.isEmpty {
                        FeedStateView(message: error) { Task { await model.load() } }
                    } else if model.entries.isEmpty {
                        VStack(spacing: 8) {
                            Image(systemName: "note.text").font(.largeTitle).foregroundStyle(BiliPalette.rose)
                            Text("暂无私有笔记").font(.subheadline.weight(.semibold))
                            Text("点击右上角 + 新建，或在 AI 视频总结中一键保存")
                                .font(.caption2).foregroundStyle(.secondary).multilineTextAlignment(.center)
                        }
                        .padding(.top, 60)
                    } else {
                        ForEach(model.entries) { entry in
                            entryRow(entry)
                        }
                        if let error = model.errorMessage {
                            Text(error).font(.caption).foregroundStyle(.orange)
                        }
                    }
                }
                .padding(14)
            }
            .navigationTitle("我的笔记")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("完成") { dismiss() } }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { creating = true } label: { Image(systemName: "plus") }
                }
            }
            .task { await model.load() }
            .sheet(isPresented: $creating) {
                VideoNoteEditorSheet(api: api, aid: aid, noteId: nil, initialTitle: "", initialBlocks: []) { _ in
                    Task { await model.load() }
                }
            }
            .sheet(item: $editing) { entry in
                VideoNoteEditorSheet(api: api, aid: aid, noteId: entry.noteId, initialTitle: entry.title, initialBlocks: entry.document.blocks) { _ in
                    Task { await model.load() }
                }
            }
            .sheet(item: $sharingEntry) { entry in
                ShareSheet(items: [VideoNoteSharePolicy.buildText(title: entry.title, document: entry.document, bvid: bvid, videoTitle: videoTitle)])
            }
        }
    }

    private func entryRow(_ entry: PrivateVideoNoteEntry) -> some View {
        HStack(spacing: 8) {
            Button { editing = entry } label: {
                VStack(alignment: .leading, spacing: 6) {
                    Text(entry.title).font(.subheadline.weight(.semibold)).lineLimit(2)
                    if !entry.summary.isEmpty {
                        Text(entry.summary).font(.caption2).foregroundStyle(.secondary).lineLimit(2)
                    }
                    Text("\(entry.document.blocks.count) 个内容块").font(.caption2).foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            Button { sharingEntry = entry } label: {
                Image(systemName: "square.and.arrow.up").font(.caption).foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
            Button { Task { await model.delete(entry) } } label: {
                Image(systemName: "trash").font(.caption).foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassSurface(radius: 14)
    }
}

/// 视频笔记编辑器（对齐上游 VideoNoteContentCodec / VideoNoteEditorDocument：段落样式、引用、时间戳）
struct VideoNoteEditorSheet: View {
    let api: BiliAPI
    let aid: Int
    let noteId: String?
    let cid: Int
    let pageIndex: Int
    let cidCount: Int
    let onSaved: (String) -> Void
    @State private var title: String
    @State private var blocks: [VideoNoteBlock]
    @State private var saving = false
    @State private var errorMessage: String?
    @State private var showTimestampPrompt = false
    @State private var timestampInput = ""
    @Environment(\.dismiss) private var dismiss

    init(api: BiliAPI, aid: Int, noteId: String?, initialTitle: String, initialBlocks: [VideoNoteBlock], cid: Int = 0, pageIndex: Int = 0, cidCount: Int = 1, onSaved: @escaping (String) -> Void) {
        self.api = api
        self.aid = aid
        self.noteId = noteId
        self.cid = cid
        self.pageIndex = pageIndex
        self.cidCount = cidCount
        self.onSaved = onSaved
        _title = State(initialValue: initialTitle)
        _blocks = State(initialValue: initialBlocks)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    TextField("笔记标题", text: $title)
                        .font(.headline)
                        .padding(12)
                        .glassSurface(radius: 12)
                    if blocks.isEmpty {
                        Text("点击下方按钮添加段落、引用或时间戳")
                            .font(.caption).foregroundStyle(.secondary).padding(.top, 8)
                    }
                    ForEach(Array(blocks.enumerated()), id: \.offset) { index, block in
                        blockRow(index: index, block: block)
                    }
                    if let error = errorMessage {
                        Text(error).font(.caption).foregroundStyle(.orange)
                    }
                    HStack(spacing: 10) {
                        Button { addParagraph() } label: { Label("段落", systemImage: "text.alignleft") }
                        Button { addQuote() } label: { Label("引用", systemImage: "quote.bubble") }
                        Button { showTimestampPrompt = true } label: { Label("时间戳", systemImage: "clock") }
                    }
                    .font(.caption.weight(.semibold))
                    .buttonStyle(.bordered)
                    .tint(BiliPalette.rose)
                    .padding(.top, 4)
                }
                .padding(14)
            }
            .navigationTitle(noteId == nil ? "新建笔记" : "编辑笔记")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("取消") { dismiss() } }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { save() } label: {
                        if saving { ProgressView() } else { Text("保存").bold() }
                    }
                    .disabled(saving)
                }
            }
            .alert("添加时间戳", isPresented: $showTimestampPrompt) {
                TextField("秒数或 mm:ss", text: $timestampInput)
                Button("添加") { addTimestamp() }
                Button("取消", role: .cancel) { timestampInput = "" }
            } message: {
                Text("例如 125 或 02:05")
            }
        }
    }

    @ViewBuilder
    private func blockRow(index: Int, block: VideoNoteBlock) -> some View {
        switch block {
        case .text(_, let style):
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    styleButton("B", active: style.bold) { toggleStyle(index, \.bold) }
                    styleButton("H", active: style.highlight) { toggleStyle(index, \.highlight) }
                    styleButton("•", active: style.unorderedList) { toggleStyle(index, \.unorderedList) }
                    styleButton("I", active: style.italic) { toggleStyle(index, \.italic) }
                    styleButton("U", active: style.underline) { toggleStyle(index, \.underline) }
                    styleButton("S", active: style.strikethrough) { toggleStyle(index, \.strikethrough) }
                    Spacer()
                    deleteButton(index)
                }
                TextField("段落内容", text: textBinding(index), axis: .vertical)
                    .lineLimit(1...8)
                    .font(.subheadline)
                    .padding(6)
                    .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 8))
            }
            .padding(10)
            .glassSurface(radius: 12)
        case .quote:
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Label("引用", systemImage: "quote.opening").font(.caption2).foregroundStyle(.secondary)
                    Spacer()
                    deleteButton(index)
                }
                HStack(spacing: 8) {
                    RoundedRectangle(cornerRadius: 2).fill(BiliPalette.rose).frame(width: 3, height: 36)
                    TextField("引用内容", text: textBinding(index), axis: .vertical)
                        .lineLimit(1...6)
                        .font(.subheadline)
                }
            }
            .padding(10)
            .glassSurface(radius: 12)
        case .timestamp(let seconds, _, _, _, let label):
            HStack(spacing: 8) {
                Image(systemName: "clock").foregroundStyle(BiliPalette.rose)
                Text(label).font(.caption.weight(.semibold)).foregroundStyle(BiliPalette.sky)
                Text("[\(VideoNoteContentCodec.formatTimestamp(seconds))]")
                    .font(.caption2.monospacedDigit()).foregroundStyle(.secondary)
                Spacer()
                deleteButton(index)
            }
            .padding(10)
            .glassSurface(radius: 12)
        }
    }

    private func styleButton(_ label: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label).font(.caption.weight(active ? .bold : .regular))
                .foregroundStyle(active ? BiliPalette.rose : Color.secondary)
                .frame(width: 24, height: 24)
                .background(active ? BiliPalette.rose.opacity(0.15) : Color.clear, in: RoundedRectangle(cornerRadius: 6))
        }
        .buttonStyle(.plain)
    }

    private func deleteButton(_ index: Int) -> some View {
        Button {
            guard blocks.indices.contains(index) else { return }
            blocks.remove(at: index)
        } label: {
            Image(systemName: "trash").font(.caption).foregroundStyle(.secondary)
        }
        .buttonStyle(.plain)
    }

    private func textBinding(_ index: Int) -> Binding<String> {
        Binding(get: {
            guard blocks.indices.contains(index) else { return "" }
            switch blocks[index] {
            case .text(let text, _): return text
            case .quote(let text): return text
            default: return ""
            }
        }, set: { newValue in
            guard blocks.indices.contains(index) else { return }
            switch blocks[index] {
            case .text(_, let style): blocks[index] = .text(newValue, style)
            case .quote: blocks[index] = .quote(newValue)
            default: break
            }
        })
    }

    private func toggleStyle(_ index: Int, _ keyPath: WritableKeyPath<VideoNoteTextStyle, Bool>) {
        guard blocks.indices.contains(index), case .text(let text, var style) = blocks[index] else { return }
        style[keyPath: keyPath].toggle()
        blocks[index] = .text(text, style)
    }

    private func addParagraph() { blocks.append(.text("", VideoNoteTextStyle())) }
    private func addQuote() { blocks.append(.quote("")) }

    private func addTimestamp() {
        let seconds = parseTimestamp(timestampInput)
        timestampInput = ""
        blocks.append(.timestamp(seconds: seconds, cid: cid, index: pageIndex, cidCount: max(1, cidCount), label: VideoNoteContentCodec.formatTimestamp(seconds)))
    }

    private func parseTimestamp(_ raw: String) -> Int {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        let parts = trimmed.split(separator: ":")
        if parts.count == 2, let m = Int(parts[0]), let s = Int(parts[1]) { return max(0, m * 60 + s) }
        if parts.count == 3, let h = Int(parts[0]), let m = Int(parts[1]), let s = Int(parts[2]) { return max(0, h * 3600 + m * 60 + s) }
        return max(0, Int(trimmed) ?? 0)
    }

    private func save() {
        guard aid > 0 else { errorMessage = "缺少视频 aid"; return }
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let usable = blocks.filter { block in
            switch block {
            case .text(let text, _): return !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            case .quote(let text): return !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            case .timestamp: return true
            }
        }
        guard !usable.isEmpty else { errorMessage = "请输入笔记内容"; return }
        let finalTitle = cleanTitle.isEmpty ? "视频笔记" : cleanTitle
        let document = VideoNoteDocument(title: finalTitle, blocks: usable)
        saving = true
        errorMessage = nil
        Task {
            do {
                let savedId = try await api.savePrivateVideoNote(aid: aid, noteId: noteId, title: finalTitle, document: document)
                saving = false
                onSaved(savedId)
                dismiss()
            } catch {
                saving = false
                errorMessage = error.localizedDescription
            }
        }
    }
}
