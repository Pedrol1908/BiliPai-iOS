import SwiftUI
import CoreMedia

struct ListenVideoMode: View {
    let api: BiliAPI
    let vault: CredentialVault
    let queue: [FeedItem]
    @StateObject private var model: ListenModeModel
    @State private var importLyrics = false
    @State private var showHistory = false
    @State private var showLocalAudio = false
    @Environment(\.dismiss) private var dismiss

    init(api: BiliAPI, vault: CredentialVault, queue: [FeedItem]) {
        self.api = api
        self.vault = vault
        self.queue = queue
        _model = StateObject(wrappedValue: ListenModeModel(api: api, vault: vault, queue: queue))
    }

    var body: some View {
        ZStack {
            LinearGradient(colors: [BiliPalette.rose.opacity(0.35), BiliPalette.violet.opacity(0.25), Color(.systemBackground)],
                           startPoint: .topLeading, endPoint: .bottomTrailing).ignoresSafeArea()
            VStack(spacing: 20) {
                HStack {
                    Button { dismiss() } label: { Image(systemName: "chevron.down").font(.title2) }
                    Spacer()
                    Text("听视频 · \(model.index + 1)/\(model.queue.count)").font(.caption).foregroundStyle(.secondary)
                    Spacer()
                    Button { Task { await model.loadMusicRanking() } } label: { Image(systemName: "music.note.list") }
                    Button { importLyrics = true } label: { Image(systemName: "text.bubble") }
                    Button { showHistory = true } label: { Image(systemName: "clock.arrow.circlepath") }
                    Button { showLocalAudio = true } label: { Image(systemName: "music.note.house") }
                }
                Spacer()
                if model.vinylMode { vinylDisc } else { coverCard }
                VStack(spacing: 12) {
                    Text(model.current?.title ?? "").font(.headline).lineLimit(2).multilineTextAlignment(.center)
                    Text(model.current?.owner?.name ?? "").font(.subheadline).foregroundStyle(.secondary)
                    if let notice = model.resumeNotice {
                        Text(notice).font(.caption2).foregroundStyle(BiliPalette.rose)
                    }
                    lyricPreview
                    Slider(value: Binding(get: { model.elapsed }, set: { model.player?.seek(to: CMTime(seconds: $0, preferredTimescale: 600)) }),
                           in: 0...max(1, model.duration))
                    .tint(BiliPalette.rose)
                    HStack(spacing: 30) {
                        Button { model.previous() } label: { Image(systemName: "backward.fill").font(.title) }
                        Button { model.toggle() } label: {
                            Image(systemName: model.isPlaying ? "pause.circle.fill" : "play.circle.fill").font(.system(size: 52))
                        }
                        .foregroundStyle(BiliPalette.rose)
                        Button { model.next() } label: { Image(systemName: "forward.fill").font(.title) }
                    }
                    HStack(spacing: 12) {
                        Button(model.vinylMode ? "黑胶" : "封面") { model.vinylMode.toggle() }
                            .font(.caption).buttonStyle(.bordered)
                        Menu("定时关闭：\(model.sleepMinutes == 0 ? "关" : "\(model.sleepMinutes)分钟")") {
                            ForEach([0, 15, 30, 60], id: \.self) { m in Button(m == 0 ? "关闭定时" : "\(m) 分钟") { model.setSleep(m) } }
                        }
                        .font(.caption).buttonStyle(.bordered)
                    }
                    if let error = model.errorMessage { Text(error).font(.caption).foregroundStyle(.orange) }
                }
                Spacer()
            }
            .padding(20)
        }
        .task { await model.loadCurrent() }
        .onDisappear { model.stop() }
        .sheet(isPresented: $showHistory) {
            ListenHistorySheet { entry in
                model.playEntry(entry)
            }
        }
        .sheet(isPresented: $showLocalAudio) {
            LocalAudioLibrarySheet()
        }
        .fileImporter(isPresented: $importLyrics, allowedContentTypes: [.plainText]) { result in
            if case .success(let url) = result { model.importLyrics(url: url) }
        }
    }

    private var vinylDisc: some View {
        ZStack {
            Circle().fill(.black.opacity(0.85)).frame(width: 260, height: 260)
            Circle().stroke(.white.opacity(0.12), lineWidth: 1).frame(width: 236, height: 236)
            Circle().stroke(.white.opacity(0.08), lineWidth: 1).frame(width: 210, height: 210)
            PosterImage(url: model.current?.pic, ratio: 1, cornerRadius: 65).frame(width: 130, height: 130)
            Circle().fill(BiliPalette.rose).frame(width: 18, height: 18)
        }
        .shadow(color: .black.opacity(0.25), radius: 20)
    }

    private var coverCard: some View {
        PosterImage(url: model.current?.pic, ratio: 1, cornerRadius: 24)
            .frame(width: 260, height: 260)
            .shadow(color: .black.opacity(0.2), radius: 20)
    }

    private var lyricPreview: some View {
        Group {
            if let idx = LyricsParser.activeIndex(model.lyrics, at: model.elapsed), model.lyrics.indices.contains(idx) {
                Text(model.lyrics[idx].text).font(.footnote).foregroundStyle(BiliPalette.rose).lineLimit(1)
            } else {
                Text("导入 .lrc 歌词可显示同步歌词").font(.caption2).foregroundStyle(.secondary)
            }
        }
        .frame(height: 22)
    }
}