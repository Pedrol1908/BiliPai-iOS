import SwiftUI

/// 听视频播放历史（适配上游 PlayHistorySheet）
struct ListenHistorySheet: View {
    let onSelect: (ListenHistoryEntry) -> Void
    @ObservedObject private var store = ListenHistoryStore.shared
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 8) {
                    if store.entries.isEmpty {
                        FeedStateView(message: "暂无播放历史", retry: nil)
                    } else {
                        ForEach(store.entries) { entry in
                            Button {
                                dismiss()
                                onSelect(entry)
                            } label: {
                                historyRow(entry)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(14)
            }
            .navigationTitle("播放历史")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    if !store.entries.isEmpty { Button("清空", role: .destructive) { store.clear() } }
                }
                ToolbarItem(placement: .topBarTrailing) { Button("完成") { dismiss() } }
            }
        }
    }

    private func historyRow(_ entry: ListenHistoryEntry) -> some View {
        HStack(spacing: 10) {
            PosterImage(url: entry.cover, ratio: 1, cornerRadius: 8).frame(width: 52, height: 52)
            VStack(alignment: .leading, spacing: 3) {
                Text(entry.title).font(.subheadline.weight(.semibold)).lineLimit(2)
                Text(entry.artist).font(.caption2).foregroundStyle(.secondary).lineLimit(1)
                Text(Self.dateText(entry.playedAt)).font(.caption2).foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
            Image(systemName: "play.circle").font(.title3).foregroundStyle(BiliPalette.rose)
        }
        .padding(10)
        .glassSurface(radius: 12)
    }

    private static func dateText(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MM-dd HH:mm"
        return formatter.string(from: date)
    }
}
