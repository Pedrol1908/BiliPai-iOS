import SwiftUI
import AVKit

struct DownloadScreen: View {
    @ObservedObject var manager: DownloadManager
    @State private var playingRecord: DownloadRecord?

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                if manager.records.isEmpty {
                    FeedStateView(message: "暂无离线缓存，可在视频详情页下载", retry: nil)
                } else {
                    ForEach(manager.records) { record in
                        HStack(spacing: 10) {
                            VStack(alignment: .leading, spacing: 5) {
                                Text(record.title).font(.subheadline.weight(.medium)).lineLimit(2)
                                Text(record.completed ? "已缓存 · 可离线播放" : String(format: "下载中 %.0f%%", record.progress * 100))
                                    .font(.caption).foregroundStyle(record.completed ? .green : .secondary)
                                if !record.completed {
                                    ProgressView(value: record.progress).tint(BiliPalette.rose)
                                }
                            }
                            Spacer()
                            if record.completed, manager.localPlaybackURL(for: record) != nil {
                                Button { playingRecord = record } label: {
                                    Image(systemName: "play.circle.fill").font(.title2).foregroundStyle(BiliPalette.rose)
                                }
                                .buttonStyle(.plain)
                            }
                            Button { manager.delete(record) } label: {
                                Image(systemName: "trash").foregroundStyle(.secondary)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(12)
                        .glassSurface(radius: 14)
                    }
                }
            }
            .padding(14)
        }
        .navigationTitle("离线缓存")
        .sheet(item: $playingRecord) { record in
            OfflinePlayerSheet(url: manager.localPlaybackURL(for: record), title: record.title)
        }
    }
}

struct OfflinePlayerSheet: View {
    let url: URL?
    let title: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Group {
                if let url {
                    VideoPlayer(player: AVPlayer(url: url))
                } else {
                    FeedStateView(message: "离线文件不存在", retry: nil)
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("完成") { dismiss() } } }
        }
    }
}