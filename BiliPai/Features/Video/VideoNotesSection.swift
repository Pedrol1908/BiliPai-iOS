import SwiftUI

@MainActor
final class VideoNotesModel: ObservableObject {
    @Published private(set) var notes: [VideoNote] = []
    @Published private(set) var loading = false
    @Published private(set) var hint: String?
    private let api: BiliAPI
    let aid: Int

    init(api: BiliAPI, aid: Int) { self.api = api; self.aid = aid }

    func load() async {
        guard aid > 0 else { return }
        loading = true
        do {
            let payload = try await api.videoNotes(aid: aid)
            notes = payload.list ?? []
            hint = payload.message
        } catch {
            hint = error.localizedDescription
        }
        loading = false
    }
}

/// 视频笔记区（适配上游 feature/video 的笔记能力）：展示公开笔记摘要，可打开完整笔记网页
struct VideoNotesSection: View {
    let api: BiliAPI
    let aid: Int
    let bvid: String?
    let videoTitle: String?
    @StateObject private var model: VideoNotesModel
    @State private var webNote: VideoNote?
    @State private var showPrivateNotes = false

    init(api: BiliAPI, aid: Int, bvid: String? = nil, videoTitle: String? = nil) {
        self.api = api
        self.aid = aid
        self.bvid = bvid
        self.videoTitle = videoTitle
        _model = StateObject(wrappedValue: VideoNotesModel(api: api, aid: aid))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: "note.text").foregroundStyle(BiliPalette.rose)
                Text("视频笔记").font(.headline)
                if model.loading { ProgressView().scaleEffect(0.7) }
                Spacer()
                Button { showPrivateNotes = true } label: {
                    Label("我的笔记", systemImage: "note.text")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(BiliPalette.rose)
                }
                .buttonStyle(.plain)
            }
            if model.notes.isEmpty {
                if let hint = model.hint, !hint.isEmpty {
                    Text(hint).font(.caption).foregroundStyle(.secondary)
                }
            } else {
                ForEach(model.notes) { note in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(note.title ?? "笔记").font(.subheadline.weight(.semibold))
                        if let summary = note.summary, !summary.isEmpty {
                            Text(summary).font(.footnote).foregroundStyle(.secondary).lineLimit(3)
                        }
                        HStack(spacing: 8) {
                            Text(note.author?.name ?? "").font(.caption2).foregroundStyle(.secondary)
                            if let pub = note.pubtime {
                                Text(pub).font(.caption2).foregroundStyle(.secondary)
                            }
                            Spacer()
                            if URL(string: note.webUrl ?? "") != nil {
                                Button("查看完整笔记") { webNote = note }
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(BiliPalette.sky)
                            }
                        }
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .glassSurface(radius: 14)
                }
            }
        }
        .task { if model.notes.isEmpty { await model.load() } }
        .sheet(item: $webNote) { note in
            NavigationStack {
                if let url = URL(string: note.webUrl ?? "") {
                    WebScreen(url: url, title: note.title ?? "笔记")
                }
            }
        }
        .sheet(isPresented: $showPrivateNotes) {
            PrivateVideoNotesSheet(api: api, aid: aid, bvid: bvid, videoTitle: videoTitle)
        }
    }
}