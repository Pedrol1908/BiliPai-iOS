import Foundation
import SwiftUI

enum DownloadStatus: String, Codable {
    case queued, downloading, paused, completed, failed
}

/// 离线下载管理器：串行队列 + 断点续传 + 暂停/恢复/重试 + 批量入队
/// 适配上游 ResumableAssetDownloader / DownloadQueuePolicy / DownloadResumePolicy
@MainActor
final class DownloadManager: ObservableObject {
    static var shared: DownloadManager?
    @Published private(set) var records: [DownloadRecord] = []
    private let storageKey = "bilipai.downloads.v1"
    private let api: BiliAPI
    private var activeID: String?
    private var activeDownloader: ResumableFileDownloader?
    private var pauseRequested = false
    private var worker: Task<Void, Never>?

    init(api: BiliAPI) {
        self.api = api
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let saved = try? JSONDecoder().decode([DownloadRecord].self, from: data) {
            records = saved.map { DownloadPersistencePolicy.normalizeRestoredRecord($0) }
        }
        save()
    }

    private var directory: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("BiliPaiOffline", isDirectory: true)
    }

    private var resumeDirectory: URL {
        directory.appendingPathComponent("resume", isDirectory: true)
    }

    private func resumeFileURL(_ key: String) -> URL {
        resumeDirectory.appendingPathComponent("\(key).data")
    }

    func localPlaybackURL(for record: DownloadRecord) -> URL? {
        let url = directory.appendingPathComponent(record.videoPath)
        return FileManager.default.fileExists(atPath: url.path) ? url : nil
    }

    /// 离线音频轨文件（DASH 下载的独立音频轨）
    func localAudioURL(for record: DownloadRecord) -> URL? {
        guard let audio = record.audioPath else { return nil }
        let url = directory.appendingPathComponent(audio)
        return FileManager.default.fileExists(atPath: url.path) ? url : nil
    }

    func status(of record: DownloadRecord) -> DownloadStatus {
        if record.completed { return .completed }
        return DownloadStatus(rawValue: record.status ?? "") ?? .queued
    }

    /// 离线文件占用空间（视频 + 音频）
    var totalStorageBytes: Int64 {
        records.reduce(0) { partial, record in
            var size = partial + fileSize(record.videoPath)
            if let audio = record.audioPath { size += fileSize(audio) }
            return size
        }
    }

    private func fileSize(_ relativePath: String) -> Int64 {
        let url = directory.appendingPathComponent(relativePath)
        let attrs = try? FileManager.default.attributesOfItem(atPath: url.path)
        return (attrs?[.size] as? NSNumber)?.int64Value ?? 0
    }

    // MARK: - 入队

    @discardableResult
    func enqueue(bvid: String, cid: Int, aid: Int, title: String, quality: Int) async -> String? {
        let id = "\(bvid)-\(cid)"
        if let existing = records.first(where: { $0.id == id }) {
            if existing.completed { return id }
            updateStatus(id: id, to: .queued)
            startWorkerIfNeeded()
            return id
        }
        guard let source = try? await api.playback(bvid: bvid, cid: cid, quality: quality),
              let (videoURL, audioURL) = PlayerModel.pickStreams(from: source) else { return nil }
        let videoName = "\(id)-video.mp4"
        let audioName = "\(id)-audio.m4a"
        let record = DownloadRecord(
            id: id, bvid: bvid, cid: cid, aid: aid, title: title, quality: quality,
            videoPath: videoName, audioPath: audioURL != nil ? audioName : nil,
            completed: false, progress: 0, createdAt: Date(),
            status: DownloadStatus.queued.rawValue,
            sourceVideoURL: videoURL, sourceAudioURL: audioURL
        )
        records.insert(record, at: 0)
        save()
        startWorkerIfNeeded()
        return id
    }

    /// 批量缓存（适配上游 BatchDownloadQueuePolicy）：按列表顺序入队，最多 limit 个
    @discardableResult
    func batchEnqueue(_ items: [FeedItem], quality: Int, limit: Int = 20) async -> Int {
        var count = 0
        for item in items.prefix(limit) {
            guard let bvid = item.bvid else { continue }
            var cid = item.cid?.value ?? 0
            var aid = item.aid?.value ?? 0
            if cid <= 0 || aid <= 0 {
                if let info = try? await api.detail(bvid: bvid) {
                    cid = info.cid?.value ?? 0
                    aid = info.aid?.value ?? 0
                }
            }
            guard cid > 0, aid > 0 else { continue }
            let id = await enqueue(bvid: bvid, cid: cid, aid: aid, title: item.title ?? bvid, quality: quality)
            if id != nil { count += 1 }
        }
        return count
    }

    // MARK: - 队列控制

    func pause(_ record: DownloadRecord) {
        guard record.id == activeID, DownloadQueuePolicy.isActive(status(of: record)) else { return }
        pauseRequested = true
        activeDownloader?.pause()
    }

    func resume(_ record: DownloadRecord) {
        let s = status(of: record)
        guard s == .paused || s == .failed else { return }
        if let idx = records.firstIndex(where: { $0.id == record.id }) {
            records[idx].automaticRetries = nil
            records[idx].retryNotBefore = nil
        }
        updateStatus(id: record.id, to: .queued)
        startWorkerIfNeeded()
    }

    func retry(_ record: DownloadRecord) { resume(record) }

    /// 全部暂停：排队中的任务标记暂停，正在下载的当前任务请求暂停
    func pauseAll() {
        for idx in records.indices where records[idx].status == DownloadStatus.queued.rawValue {
            records[idx].status = DownloadStatus.paused.rawValue
        }
        if let active = records.first(where: { $0.id == activeID }) {
            pause(active)
        }
        save()
    }

    /// 全部继续：暂停/失败的任务重新入队并启动串行队列
    func resumeAll() {
        for idx in records.indices {
            let s = records[idx].status
            if s == DownloadStatus.paused.rawValue || s == DownloadStatus.failed.rawValue {
                records[idx].status = DownloadStatus.queued.rawValue
                records[idx].automaticRetries = nil
                records[idx].retryNotBefore = nil
            }
        }
        save()
        startWorkerIfNeeded()
    }

    /// 清除已完成任务及其本地文件
    func clearCompleted() {
        let completed = records.filter { $0.completed }
        for record in completed {
            delete(record)
        }
    }

    func delete(_ record: DownloadRecord) {
        if record.id == activeID {
            pauseRequested = false
            activeDownloader?.cancel()
        }
        let cleanup = DownloadCleanupPolicy.resolve(record: record, taskDirectoryPath: directory.path, resumeDirectoryPath: resumeDirectory.path)
        for path in cleanup.filePaths {
            try? FileManager.default.removeItem(atPath: path)
        }
        records.removeAll { $0.id == record.id }
        save()
    }

    // MARK: - 串行执行队列

    private func startWorkerIfNeeded() {
        guard worker == nil else { return }
        worker = Task { [weak self] in
            await self?.processQueue()
        }
    }

    private func processQueue() async {
        while true {
            let now = Date()
            if let nextID = DownloadQueuePolicy.resolveNextQueuedDownloadIDs(records: records, maxConcurrent: 1, now: now).first,
               let next = records.first(where: { $0.id == nextID }) {
                await run(next)
                continue
            }
            let pending = records.compactMap { record -> Date? in
                guard status(of: record) == .queued, let readyAt = record.retryNotBefore, readyAt > now else { return nil }
                return readyAt
            }
            guard let soonest = pending.min() else { break }
            let waitSeconds = min(max(soonest.timeIntervalSinceNow, 0.5), 5.0)
            try? await Task.sleep(nanoseconds: UInt64(waitSeconds * 1_000_000_000))
        }
        worker = nil
    }

    private func run(_ record: DownloadRecord) async {
        let id = record.id
        guard let idx = records.firstIndex(where: { $0.id == id }) else { return }
        activeID = id
        pauseRequested = false
        records[idx].status = DownloadStatus.downloading.rawValue
        save()

        let downloader = ResumableFileDownloader()
        activeDownloader = downloader
        var workingRecord = record
        if DownloadQueuePolicy.shouldRefreshStaleDownloadURLs(createdAt: record.createdAt),
           let source = try? await api.playback(bvid: record.bvid, cid: record.cid, quality: record.quality),
           let (videoURL, audioURL) = PlayerModel.pickStreams(from: source) {
            workingRecord.sourceVideoURL = videoURL
            workingRecord.sourceAudioURL = audioURL
            if let currentIndex = records.firstIndex(where: { $0.id == id }) {
                records[currentIndex].sourceVideoURL = videoURL
                records[currentIndex].sourceAudioURL = audioURL
                save()
            }
        }
        let headers = DownloadRequestHeaders.buildHeaders(vault: api.transport.vault)
        var currentTrack = "video"
        do {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            try FileManager.default.createDirectory(at: resumeDirectory, withIntermediateDirectories: true)
            let hasAudio = workingRecord.audioPath != nil && workingRecord.sourceAudioURL != nil

            // 1) 视频轨
            let videoDest = directory.appendingPathComponent(record.videoPath)
            let videoResume = try? Data(contentsOf: resumeFileURL("\(id)-video"))
            if let videoURL = workingRecord.sourceVideoURL {
                if !FileManager.default.fileExists(atPath: videoDest.path) || videoResume != nil {
                    try await downloader.download(urlString: videoURL, headers: headers, resumeData: videoResume, destination: videoDest) { [weak self] value in
                        Task { @MainActor in
                            self?.setProgress(id: id, value: value * (hasAudio ? 0.6 : 1.0))
                        }
                    }
                    try? FileManager.default.removeItem(at: resumeFileURL("\(id)-video"))
                }
            } else if !FileManager.default.fileExists(atPath: videoDest.path) {
                throw BiliError.transport("缺少下载地址，请重新添加任务")
            }

            // 2) 音频轨
            if hasAudio, let audioURL = workingRecord.sourceAudioURL {
                currentTrack = "audio"
                setProgress(id: id, value: 0.6)
                let audioDest = directory.appendingPathComponent(workingRecord.audioPath ?? "\(id)-audio.m4a")
                let audioResume = try? Data(contentsOf: resumeFileURL("\(id)-audio"))
                if !FileManager.default.fileExists(atPath: audioDest.path) || audioResume != nil {
                    try await downloader.download(urlString: audioURL, headers: headers, resumeData: audioResume, destination: audioDest) { [weak self] value in
                        Task { @MainActor in
                            self?.setProgress(id: id, value: 0.6 + value * 0.4)
                        }
                    }
                    try? FileManager.default.removeItem(at: resumeFileURL("\(id)-audio"))
                }
            }

            finishRecord(id: id, status: .completed, progress: 1)
        } catch {
            // 等待系统回调写入 resumeData
            try? await Task.sleep(nanoseconds: 300_000_000)
            if let data = downloader.resumeData {
                try? data.write(to: resumeFileURL("\(id)-\(currentTrack)"))
            }
            let wasPaused = pauseRequested
            if !wasPaused,
               let delay = DownloadRetryPolicy.automaticRetryDelay(attempt: record.automaticRetries ?? 0),
               DownloadRetryPolicy.isRetryable(error),
               let idx = records.firstIndex(where: { $0.id == id }) {
                records[idx].automaticRetries = (record.automaticRetries ?? 0) + 1
                records[idx].retryNotBefore = Date().addingTimeInterval(delay)
                records[idx].status = DownloadStatus.queued.rawValue
                save()
            } else {
                finishRecord(id: id, status: wasPaused ? .paused : .failed, progress: nil)
            }
        }
        activeID = nil
        activeDownloader = nil
        pauseRequested = false
    }

    // MARK: - 状态更新

    private func setProgress(id: String, value: Double) {
        guard let idx = records.firstIndex(where: { $0.id == id }), !records[idx].completed else { return }
        let clamped = min(DownloadProgressPolicy.sanitize(value), 0.99)
        if abs(records[idx].progress - clamped) >= 0.01 {
            records[idx].progress = clamped
            // 进度刷新不频繁落盘，完成/暂停时统一保存
        }
    }

    private func updateStatus(id: String, to status: DownloadStatus) {
        guard let idx = records.firstIndex(where: { $0.id == id }) else { return }
        records[idx].status = status.rawValue
        save()
    }

    private func finishRecord(id: String, status: DownloadStatus, progress: Double?) {
        guard let idx = records.firstIndex(where: { $0.id == id }) else { return }
        records[idx].status = status.rawValue
        if let progress { records[idx].progress = progress }
        records[idx].completed = status == .completed
        if status == .completed {
            records[idx].automaticRetries = nil
            records[idx].retryNotBefore = nil
        }
        save()
    }

    private func save() {
        if let data = try? JSONEncoder().encode(records) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }
}