import SwiftUI
import AVFoundation
import MediaPlayer
import UIKit
import UniformTypeIdentifiers

@MainActor
final class LocalAudioPlayerModel: ObservableObject {
    @Published private(set) var track: LocalAudioTrack
    @Published private(set) var isPlaying = false
    @Published private(set) var currentTime: TimeInterval = 0
    @Published private(set) var duration: TimeInterval = 0
    @Published private(set) var lyrics: [LyricLine] = []
    @Published var shuffle = false
    @Published var repeatMode: LocalRepeatMode = .all
    @Published var sleepMinutes = 0
    @Published var rate: Float = 1.0 { didSet { if isPlaying { player?.rate = rate } } }
    private var sleepDeadline: Date?
    private var player: AVPlayer?
    private var ticker: Timer?
    private let tracks: [LocalAudioTrack]
    private var index: Int

    init(tracks: [LocalAudioTrack], initialIndex: Int) {
        let safeIndex = tracks.indices.contains(initialIndex) ? initialIndex : 0
        self.tracks = tracks
        self.index = safeIndex
        self.track = tracks[safeIndex]
        self.lyrics = LyricsParser.parse(tracks[safeIndex].lyrics ?? "")
    }

    func start() {
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
        try? AVAudioSession.sharedInstance().setActive(true)
        NowPlayingController.shared.register()
        NowPlayingController.shared.onToggle = { [weak self] in self?.toggle() }
        NowPlayingController.shared.onNext = { [weak self] in self?.next() }
        NowPlayingController.shared.onPrevious = { [weak self] in self?.previous() }
        loadCurrent()
    }

    private func loadCurrent() {
        player?.pause()
        let p = AVPlayer(url: track.url)
        player = p
        currentTime = 0
        duration = track.duration > 0 ? track.duration : (p.currentItem?.duration.seconds ?? 0)
        lyrics = LyricsParser.parse(track.lyrics ?? "")
        p.play()
        p.rate = rate
        isPlaying = true
        NowPlayingController.shared.update(title: track.displayTitle, artist: track.displayArtist, duration: duration)
        ticker?.invalidate()
        ticker = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self, let p = self.player else { return }
                let t = p.currentTime().seconds
                if t.isFinite { self.currentTime = max(0, t) }
                if let d = p.currentItem?.duration.seconds, d.isFinite, d > 0 { self.duration = d }
                if self.isPlaying, self.duration > 1, self.currentTime >= self.duration - 0.2 {
                    self.handleTrackEnded()
                }
                if let deadline = self.sleepDeadline, deadline.timeIntervalSinceNow <= 0 {
                    self.player?.pause()
                    self.isPlaying = false
                    self.sleepDeadline = nil
                    self.sleepMinutes = 0
                }
            }
        }
    }

    func toggle() {
        guard let player else { return }
        if isPlaying { player.pause() }
        else { player.play(); player.rate = rate }
        isPlaying.toggle()
    }

    func seek(_ time: TimeInterval) {
        let clamped = min(max(time, 0), max(duration, 0))
        player?.seek(to: CMTime(seconds: clamped, preferredTimescale: 600))
        currentTime = clamped
    }

    private func handleTrackEnded() {
        if repeatMode == .one {
            seek(0)
            player?.play()
            player?.rate = rate
            isPlaying = true
            return
        }
        if shuffle, tracks.count > 1 {
            var nextIndex = index
            while nextIndex == index { nextIndex = Int.random(in: 0..<tracks.count) }
            index = nextIndex
            track = tracks[index]
            loadCurrent()
            return
        }
        if index + 1 < tracks.count {
            next()
        } else if repeatMode == .all, !tracks.isEmpty {
            index = 0
            track = tracks[0]
            loadCurrent()
        } else {
            isPlaying = false
            player?.pause()
        }
    }

    func setSleep(_ minutes: Int) {
        sleepMinutes = minutes
        sleepDeadline = minutes > 0 ? Date().addingTimeInterval(TimeInterval(minutes * 60)) : nil
    }

    func toggleShuffle() { shuffle.toggle() }

    func cycleRepeatMode() {
        switch repeatMode {
        case .off: repeatMode = .all
        case .all: repeatMode = .one
        case .one: repeatMode = .off
        }
    }

    func next() {
        guard index + 1 < tracks.count else { return }
        index += 1
        track = tracks[index]
        loadCurrent()
    }

    func previous() {
        guard index > 0 else { return }
        index -= 1
        track = tracks[index]
        loadCurrent()
    }

    func stop() {
        ticker?.invalidate()
        ticker = nil
        player?.pause()
        player = nil
        isPlaying = false
        sleepDeadline = nil
        sleepMinutes = 0
    }
}

private struct LocalAudioGroup: Identifiable {
    let id: String
    let name: String
    let tracks: [LocalAudioTrack]
}

/// 本地音乐库（对齐上游 LocalAudioLibraryPage：导入/扫描本地音频、元数据标签、专辑封面、列表播放）
struct LocalAudioLibrarySheet: View {
    @ObservedObject private var store = LocalAudioStore.shared
    @State private var showImporter = false
    @State private var showFolderImporter = false
    @State private var showPlaylistImporter = false

    private var playlistTypes: [UTType] {
        let types = ["m3u", "m3u8", "pls"].compactMap { UTType(filenameExtension: $0) }
        return types.isEmpty ? [.plainText] : types
    }
    @State private var playTracks: [LocalAudioTrack] = []
    @State private var playIndex = 0
    @State private var showPlayer = false
    @State private var query = ""
    @State private var browseMode = 0
    @Environment(\.dismiss) private var dismiss

    private var filteredTracks: [LocalAudioTrack] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return store.tracks }
        return store.tracks.filter { track in
            track.displayTitle.localizedCaseInsensitiveContains(q)
                || track.displayArtist.localizedCaseInsensitiveContains(q)
                || track.album.localizedCaseInsensitiveContains(q)
        }
    }

    private var albumGroups: [LocalAudioGroup] {
        let grouped = Dictionary(grouping: filteredTracks) { $0.album.isEmpty ? "未知专辑" : $0.album }
        return grouped.map { LocalAudioGroup(id: $0.key, name: $0.key, tracks: $0.value.sorted { $0.displayTitle.localizedCompare($1.displayTitle) == .orderedAscending }) }
            .sorted { $0.name.localizedCompare($1.name) == .orderedAscending }
    }

    private var artistGroups: [LocalAudioGroup] {
        let grouped = Dictionary(grouping: filteredTracks) { $0.displayArtist }
        return grouped.map { LocalAudioGroup(id: $0.key, name: $0.key, tracks: $0.value.sorted { $0.displayTitle.localizedCompare($1.displayTitle) == .orderedAscending }) }
            .sorted { $0.name.localizedCompare($1.name) == .orderedAscending }
    }

    var body: some View {
        NavigationStack {
            Group {
                if store.loading && store.tracks.isEmpty {
                    ProgressView().tint(BiliPalette.rose).frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if store.tracks.isEmpty {
                    VStack(spacing: 10) {
                        Image(systemName: "music.note.list").font(.largeTitle).foregroundStyle(BiliPalette.rose)
                        Text("暂无本地音频").font(.subheadline.weight(.semibold))
                        Text("支持 mp3/flac/m4a/aac/wav/ogg/opus 等格式")
                            .font(.caption2).foregroundStyle(.secondary)
                        HStack(spacing: 10) {
                            Button("导入音频文件") { showImporter = true }
                                .buttonStyle(.borderedProminent).tint(BiliPalette.rose)
                            Button("导入文件夹") { showFolderImporter = true }
                                .buttonStyle(.bordered)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    VStack(spacing: 0) {
                        Picker("浏览方式", selection: $browseMode) {
                            Text("歌曲").tag(0)
                            Text("专辑").tag(1)
                            Text("艺术家").tag(2)
                        }
                        .pickerStyle(.segmented)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        List {
                            if browseMode == 0 {
                                ForEach(Array(filteredTracks.enumerated()), id: \.element.id) { idx, track in
                                    trackRow(track, queue: filteredTracks, index: idx)
                                }
                            } else if browseMode == 1 {
                                ForEach(albumGroups) { group in
                                    Section(group.name) {
                                        ForEach(Array(group.tracks.enumerated()), id: \.element.id) { idx, track in
                                            trackRow(track, queue: group.tracks, index: idx)
                                        }
                                    }
                                }
                            } else {
                                ForEach(artistGroups) { group in
                                    Section(group.name) {
                                        ForEach(Array(group.tracks.enumerated()), id: \.element.id) { idx, track in
                                            trackRow(track, queue: group.tracks, index: idx)
                                        }
                                    }
                                }
                            }
                        }
                        .listStyle(.plain)
                    }
                }
            }
            .navigationTitle("本地音乐")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $query, prompt: "搜索本地音乐")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("完成") { dismiss() } }
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button { showImporter = true } label: { Image(systemName: "plus") }
                    Button { showFolderImporter = true } label: { Image(systemName: "folder.badge.plus") }
                    Button { showPlaylistImporter = true } label: { Image(systemName: "music.note.list") }
                }
            }
            .task { await store.load() }
            .fileImporter(isPresented: $showImporter, allowedContentTypes: [.audio], allowsMultipleSelection: true) { result in
                if case .success(let urls) = result { Task { await store.importFiles(urls) } }
            }
            .fileImporter(isPresented: $showFolderImporter, allowedContentTypes: [.folder], allowsMultipleSelection: false) { result in
                if case .success(let urls) = result, let folder = urls.first {
                    Task { await store.importFolder(folder) }
                }
            }
            .fileImporter(isPresented: $showPlaylistImporter, allowedContentTypes: playlistTypes, allowsMultipleSelection: false) { result in
                if case .success(let urls) = result, let playlist = urls.first {
                    Task { await store.importPlaylist(playlist) }
                }
            }
            .sheet(isPresented: $showPlayer) {
                if !playTracks.isEmpty {
                    LocalAudioPlayerSheet(tracks: playTracks, initialIndex: playIndex)
                }
            }
        }
    }

    private func trackRow(_ track: LocalAudioTrack, queue: [LocalAudioTrack], index: Int) -> some View {
        HStack(spacing: 8) {
            Button {
                playTracks = queue
                playIndex = index
                showPlayer = true
            } label: {
                HStack(spacing: 10) {
                    artwork(track, size: 48)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(track.displayTitle).font(.subheadline.weight(.semibold)).lineLimit(1)
                        Text(track.displayArtist).font(.caption2).foregroundStyle(.secondary).lineLimit(1)
                    }
                    Spacer()
                    Text(Self.durationText(track.duration)).font(.caption2.monospacedDigit()).foregroundStyle(.secondary)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            Button { store.remove(track) } label: {
                Image(systemName: "trash").font(.caption).foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
        }
    }

    @ViewBuilder
    private func artwork(_ track: LocalAudioTrack, size: CGFloat) -> some View {
        if let data = track.artworkData, let image = UIImage(data: data) {
            Image(uiImage: image).resizable().scaledToFill()
                .frame(width: size, height: size)
                .clipShape(RoundedRectangle(cornerRadius: 8))
        } else {
            RoundedRectangle(cornerRadius: 8)
                .fill(BiliPalette.brandGradient)
                .frame(width: size, height: size)
                .overlay(Image(systemName: "music.note").foregroundStyle(.white))
        }
    }

    private static func durationText(_ seconds: TimeInterval) -> String {
        let total = max(0, Int(seconds))
        if total >= 3600 { return String(format: "%d:%02d:%02d", total / 3600, (total % 3600) / 60, total % 60) }
        return String(format: "%d:%02d", total / 60, total % 60)
    }
}

struct LocalAudioPlayerSheet: View {
    @StateObject private var model: LocalAudioPlayerModel
    @ObservedObject private var speedStore = SpeedOptionsStore.shared
    @Environment(\.dismiss) private var dismiss

    init(tracks: [LocalAudioTrack], initialIndex: Int) {
        _model = StateObject(wrappedValue: LocalAudioPlayerModel(tracks: tracks, initialIndex: initialIndex))
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Spacer()
                if let data = model.track.artworkData, let image = UIImage(data: data) {
                    Image(uiImage: image).resizable().scaledToFill()
                        .frame(width: 240, height: 240)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                        .shadow(color: .black.opacity(0.2), radius: 16, y: 6)
                } else {
                    RoundedRectangle(cornerRadius: 20)
                        .fill(BiliPalette.brandGradient)
                        .frame(width: 240, height: 240)
                        .overlay(Image(systemName: "music.note").font(.system(size: 64)).foregroundStyle(.white))
                }
                VStack(spacing: 6) {
                    Text(model.track.displayTitle).font(.headline).lineLimit(2).multilineTextAlignment(.center)
                    Text(model.track.displayArtist).font(.subheadline).foregroundStyle(.secondary)
                    if !model.track.album.isEmpty {
                        Text(model.track.album).font(.caption2).foregroundStyle(.secondary)
                    }
                }
                if !model.lyrics.isEmpty, let idx = LyricsParser.activeIndex(model.lyrics, at: model.currentTime), model.lyrics.indices.contains(idx) {
                    Text(model.lyrics[idx].text)
                        .font(.footnote).foregroundStyle(BiliPalette.rose)
                        .lineLimit(2).multilineTextAlignment(.center)
                        .frame(height: 40)
                }
                VStack(spacing: 4) {
                    Slider(value: Binding(get: { model.currentTime }, set: { model.seek($0) }), in: 0...max(1, model.duration))
                        .tint(BiliPalette.rose)
                    HStack {
                        Text(Self.timeText(model.currentTime)).font(.caption2.monospacedDigit()).foregroundStyle(.secondary)
                        Spacer()
                        Text(Self.timeText(model.duration)).font(.caption2.monospacedDigit()).foregroundStyle(.secondary)
                    }
                }
                .padding(.horizontal, 24)
                HStack(spacing: 28) {
                    Button { model.toggleShuffle() } label: {
                        Image(systemName: "shuffle").font(.title3)
                            .foregroundStyle(model.shuffle ? BiliPalette.rose : .secondary)
                    }
                    Button { model.previous() } label: { Image(systemName: "backward.fill").font(.title2) }
                    Button { model.toggle() } label: {
                        Image(systemName: model.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                            .font(.system(size: 56))
                    }
                    .foregroundStyle(BiliPalette.rose)
                    Button { model.next() } label: { Image(systemName: "forward.fill").font(.title2) }
                    Button { model.cycleRepeatMode() } label: {
                        Image(systemName: model.repeatMode == .one ? "repeat.1" : "repeat").font(.title3)
                            .foregroundStyle(model.repeatMode == .off ? .secondary : BiliPalette.rose)
                    }
                }
                Menu("倍速：\(String(format: "%.2gx", model.rate))") {
                    ForEach(speedStore.options, id: \.self) { option in
                        Button {
                            model.rate = Float(option)
                        } label: {
                            if abs(Double(model.rate) - option) < 0.001 {
                                Label(String(format: "%.2gx", option), systemImage: "checkmark")
                            } else {
                                Text(String(format: "%.2gx", option))
                            }
                        }
                    }
                }
                .font(.caption.weight(.semibold))
                .buttonStyle(.bordered)
                .tint(BiliPalette.rose)
                Menu("定时关闭：\(model.sleepMinutes == 0 ? "关" : "\(model.sleepMinutes) 分钟")") {
                    ForEach([0, 15, 30, 60], id: \.self) { minutes in
                        Button(minutes == 0 ? "关闭定时" : "\(minutes) 分钟") {
                            model.setSleep(minutes)
                        }
                    }
                }
                .font(.caption.weight(.semibold))
                .buttonStyle(.bordered)
                .tint(BiliPalette.rose)
                Spacer()
            }
            .padding(20)
            .navigationTitle("本地播放")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("完成") { dismiss() } } }
            .task { model.start() }
            .onDisappear { model.stop() }
        }
    }

    private static func timeText(_ t: TimeInterval) -> String {
        let total = max(0, Int(t.isFinite ? t : 0))
        if total >= 3600 { return String(format: "%d:%02d:%02d", total / 3600, (total % 3600) / 60, total % 60) }
        return String(format: "%02d:%02d", total / 60, total % 60)
    }
}
