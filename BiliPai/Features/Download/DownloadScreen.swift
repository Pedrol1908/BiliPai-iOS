import SwiftUI
import AVKit

struct DownloadScreen: View {
    @ObservedObject var manager: DownloadManager
    @AppStorage("bilipai.download.wifiOnly") private var wifiOnly = false
    @State private var playingRecord: DownloadRecord?
    @State private var selecting = false
    @State private var selectedIDs: Set<String> = []
    @State private var showBatchDeleteConfirm = false
    @State private var query = ""

    private var filteredRecords: [DownloadRecord] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return manager.records }
        return manager.records.filter { $0.title.localizedCaseInsensitiveContains(q) }
    }

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                if manager.records.isEmpty {
                    FeedStateView(message: "暂无离线缓存，可在视频详情页或收藏夹批量缓存", retry: nil)
                } else {
                    summaryBar
                    if filteredRecords.isEmpty {
                        Text("没有匹配的离线缓存").font(.footnote).foregroundStyle(.secondary).padding(.top, 20)
                    } else {
                        ForEach(filteredRecords) { record in recordRow(record) }
                    }
                }
            }
            .padding(14)
        }
        .navigationTitle("离线缓存")
        .searchable(text: $query, prompt: "搜索离线缓存")
        .toolbar {
            if selecting {
                ToolbarItem(placement: .topBarLeading) {
                    Button("完成") { selecting = false; selectedIDs.removeAll() }
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button {
                        selecting.toggle()
                        selectedIDs.removeAll()
                    } label: {
                        Label(selecting ? "退出多选" : "多选管理", systemImage: selecting ? "checkmark.circle" : "checklist")
                    }
                    Button { manager.pauseAll() } label: {
                        Label("全部暂停", systemImage: "pause.circle")
                    }
                    .disabled(!manager.records.contains { !$0.completed && (manager.status(of: $0) == .downloading || manager.status(of: $0) == .queued) })
                    Button { manager.resumeAll() } label: {
                        Label("全部继续", systemImage: "play.circle")
                    }
                    .disabled(!manager.records.contains { !$0.completed && (manager.status(of: $0) == .paused || manager.status(of: $0) == .failed) })
                    Button {
                        wifiOnly.toggle()
                    } label: {
                        Label(wifiOnly ? "仅 Wi-Fi 下载：已开启" : "仅 Wi-Fi 下载：已关闭", systemImage: wifiOnly ? "wifi" : "wifi.slash")
                    }
                    Button(role: .destructive) { manager.clearCompleted() } label: {
                        Label("清除已完成", systemImage: "trash")
                    }
                    .disabled(!manager.records.contains { $0.completed })
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .sheet(item: $playingRecord) { record in
            OfflinePlayerSheet(videoURL: manager.localPlaybackURL(for: record), audioURL: manager.localAudioURL(for: record), title: record.title)
        }
        .alert("删除选中的 \(selectedIDs.count) 个离线任务？", isPresented: $showBatchDeleteConfirm) {
            Button("删除", role: .destructive) {
                let targets = manager.records.filter { selectedIDs.contains($0.id) }
                for record in targets { manager.delete(record) }
                selectedIDs.removeAll()
                selecting = false
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text("将同时删除对应本地缓存文件与续传数据。")
        }
        .overlay(alignment: .bottom) {
            if selecting && !manager.records.isEmpty {
                HStack(spacing: 12) {
                    Text("已选 \(selectedIDs.count)").font(.caption.weight(.semibold))
                    Button("全选") { selectedIDs = Set(filteredRecords.map { $0.id }) }
                    Button("删除选中") { if !selectedIDs.isEmpty { showBatchDeleteConfirm = true } }
                        .disabled(selectedIDs.isEmpty)
                }
                .font(.caption.weight(.semibold))
                .padding(.horizontal, 14).padding(.vertical, 9)
                .background(.ultraThinMaterial, in: Capsule())
                .padding(.bottom, 16)
            }
        }
    }

    private var summaryBar: some View {
        let done = manager.records.filter { $0.completed }.count
        let active = manager.records.filter {
            let s = manager.status(of: $0)
            return s == .queued || s == .downloading
        }.count
        return HStack(spacing: 12) {
            Label("已完成 \(done)", systemImage: "checkmark.circle").foregroundStyle(.green)
            Label("队列中 \(active)", systemImage: "arrow.down.circle").foregroundStyle(BiliPalette.rose)
            Spacer()
            if wifiOnly {
                Label("仅 Wi-Fi", systemImage: "wifi").font(.caption2).foregroundStyle(BiliPalette.sky)
            }
            Text(ByteCountFormatter.string(fromByteCount: manager.totalStorageBytes, countStyle: .file))
                .foregroundStyle(.secondary)
        }
        .font(.caption.weight(.semibold))
        .padding(.horizontal, 4)
    }

    private func recordRow(_ record: DownloadRecord) -> some View {
        let status = manager.status(of: record)
        return HStack(spacing: 10) {
            if selecting {
                Image(systemName: selectedIDs.contains(record.id) ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(selectedIDs.contains(record.id) ? BiliPalette.rose : .secondary)
            }
            VStack(alignment: .leading, spacing: 5) {
                Text(record.title).font(.subheadline.weight(.medium)).lineLimit(2)
                Text(statusText(status, record: record))
                    .font(.caption)
                    .foregroundStyle(status == .completed ? .green : (status == .failed ? .orange : .secondary))
                if status != .completed {
                    ProgressView(value: record.progress).tint(BiliPalette.rose)
                }
            }
            Spacer()
            if !selecting {
                if status == .downloading {
                    Button { manager.pause(record) } label: {
                        Image(systemName: "pause.circle.fill").font(.title2).foregroundStyle(BiliPalette.sky)
                    }
                    .buttonStyle(.plain)
                } else if status == .paused || status == .failed {
                    Button { manager.resume(record) } label: {
                        Image(systemName: "play.circle.fill").font(.title2).foregroundStyle(BiliPalette.rose)
                    }
                    .buttonStyle(.plain)
                }
                if status == .completed, manager.localPlaybackURL(for: record) != nil {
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
        }
        .contentShape(Rectangle())
        .onTapGesture {
            guard selecting else { return }
            if selectedIDs.contains(record.id) { selectedIDs.remove(record.id) } else { selectedIDs.insert(record.id) }
        }
        .padding(12)
        .glassSurface(radius: 14)
    }

    private func qualityName(_ qn: Int) -> String {
        PlayerModel.defaultQualityName(qn)
    }

    private func statusText(_ status: DownloadStatus, record: DownloadRecord) -> String {
        switch status {
        case .queued: return "排队中…"
        case .downloading: return String(format: "下载中 %.0f%%（可暂停续传）", record.progress * 100)
        case .paused: return String(format: "已暂停 %.0f%% · 点击继续", record.progress * 100)
        case .completed: return "已缓存 · \(qualityName(record.quality)) · 可离线播放"
        case .failed: return "下载失败 · 点击重试"
        }
    }
}

struct OfflinePlayerSheet: View {
    let videoURL: URL?
    let audioURL: URL?
    let title: String
    @StateObject private var engine = DualStreamEngine()
    @ObservedObject private var speedStore = SpeedOptionsStore.shared
    @State private var rate: Double = 1.0
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()
                if videoURL == nil {
                    FeedStateView(message: "离线文件不存在", retry: nil)
                } else {
                    VideoLayerView(engine: engine).ignoresSafeArea(edges: .bottom)
                    if engine.isLoading { ProgressView().tint(.white) }
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Menu {
                        ForEach(speedStore.options, id: \.self) { option in
                            Button {
                                rate = option
                                engine.setRate(Float(option))
                            } label: {
                                if abs(rate - option) < 0.001 {
                                    Label(String(format: "%.2gx", option), systemImage: "checkmark")
                                } else {
                                    Text(String(format: "%.2gx", option))
                                }
                            }
                        }
                    } label: {
                        Text(String(format: "%.2gx", rate)).font(.caption.weight(.bold))
                    }
                }
                ToolbarItem(placement: .topBarTrailing) { Button("完成") { dismiss() } }
            }
            .safeAreaInset(edge: .bottom) {
                if videoURL != nil {
                    HStack(spacing: 20) {
                        Button { engine.seek(to: max(0, engine.currentTime - 10)) } label: { Image(systemName: "gobackward.10").font(.title2) }
                        Button { engine.toggle() } label: { Image(systemName: engine.isPlaying ? "pause.circle.fill" : "play.circle.fill").font(.system(size: 44)) }
                        Button { engine.seek(to: engine.currentTime + 10) } label: { Image(systemName: "goforward.10").font(.title2) }
                    }
                    .foregroundStyle(.white)
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity)
                    .background(.black.opacity(0.7))
                }
            }
            .task {
                guard let videoURL else { return }
                try? await engine.load(videoURL: videoURL.absoluteString, audioURL: audioURL?.absoluteString, mixWithOthers: false)
                engine.play()
                engine.setRate(Float(rate))
            }
            .onDisappear { engine.pause() }
        }
    }
}