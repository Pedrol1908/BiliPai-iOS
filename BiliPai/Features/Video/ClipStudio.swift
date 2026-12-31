import SwiftUI
import AVFoundation

/// 视频截取导出：下载当前播放的 DASH 音视频轨到临时文件，用 AVMutableComposition 拼接时间区间后经 AVAssetExportSession 导出 mp4
/// 适配上游 feature/video/clip/VideoClipStudioSheet
enum ClipExporter {
    @MainActor
    static func export(videoURL: URL, audioURL: URL?, start: TimeInterval, duration: TimeInterval, to outputURL: URL, progress: @escaping (Double) -> Void) async throws {
        let composition = AVMutableComposition()
        let videoAsset = AVURLAsset(url: videoURL)
        guard let sourceVideo = try await videoAsset.loadTracks(withMediaType: .video).first else {
            throw BiliError.decoding("没有可用的视频轨")
        }
        let safeStart = max(0, start)
        let safeDuration = max(1, duration)
        let timeRange = CMTimeRange(start: CMTime(seconds: safeStart, preferredTimescale: 600),
                                    duration: CMTime(seconds: safeDuration, preferredTimescale: 600))
        guard let compVideo = composition.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid) else {
            throw BiliError.decoding("无法创建视频轨")
        }
        try compVideo.insertTimeRange(timeRange, of: sourceVideo, at: .zero)
        if let audioURL {
            let audioAsset = AVURLAsset(url: audioURL)
            if let sourceAudio = try? await audioAsset.loadTracks(withMediaType: .audio).first,
               let compAudio = composition.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid) {
                try? compAudio.insertTimeRange(timeRange, of: sourceAudio, at: .zero)
            }
        }
        try? FileManager.default.removeItem(at: outputURL)
        guard let session = AVAssetExportSession(asset: composition, presetName: AVAssetExportPresetHighestQuality) else {
            throw BiliError.decoding("无法创建导出会话")
        }
        session.timeRange = CMTimeRange(start: .zero, duration: timeRange.duration)
        if #available(iOS 18.0, *) {
            try await session.export(to: outputURL, as: .mp4)
        } else {
            session.outputURL = outputURL
            session.outputFileType = .mp4
            let timer = Timer.scheduledTimer(withTimeInterval: 0.2, repeats: true) { _ in
                progress(Double(session.progress))
            }
            await withCheckedContinuation { (cont: CheckedContinuation<Void, Never>) in
                session.exportAsynchronously { cont.resume() }
            }
            timer.invalidate()
            if session.status != .completed {
                throw session.error ?? BiliError.transport("导出失败")
            }
        }
    }
}

@MainActor
final class ClipStudioModel: ObservableObject {
    @Published var start: TimeInterval
    @Published var clipDuration: TimeInterval
    @Published private(set) var exporting = false
    @Published private(set) var progress: Double = 0
    @Published private(set) var stage = ""
    @Published var outputURL: URL?
    @Published var errorMessage: String?

    let totalDuration: TimeInterval
    let videoURL: String
    let audioURL: String?
    let title: String
    private let headers: [String: String]

    init(videoURL: String, audioURL: String?, title: String, currentTime: TimeInterval, totalDuration: TimeInterval, cookie: String) {
        self.videoURL = videoURL
        self.audioURL = audioURL
        self.title = title
        let total = max(totalDuration.isFinite ? totalDuration : 0, currentTime + 1, 1)
        self.totalDuration = total
        let initialStart = min(max(0, currentTime), max(0, total - 1))
        self.start = initialStart
        self.clipDuration = min(30, max(5, total - initialStart))
        var h = ["User-Agent": "Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X)", "Referer": "https://www.bilibili.com/"]
        if !cookie.isEmpty { h["Cookie"] = cookie }
        self.headers = h
    }

    func export() async {
        guard !exporting else { return }
        exporting = true
        errorMessage = nil
        outputURL = nil
        progress = 0
        stage = "下载素材…"
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("ClipStudio-\(UUID().uuidString)", isDirectory: true)
        do {
            try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            let videoFile = dir.appendingPathComponent("video.m4s")
            try await fetch(videoURL, to: videoFile)
            var audioFile: URL?
            if let audioURL, !audioURL.isEmpty {
                let file = dir.appendingPathComponent("audio.m4s")
                try await fetch(audioURL, to: file)
                audioFile = file
            }
            stage = "剪辑合成中…"
            progress = 0.4
            let output = FileManager.default.temporaryDirectory.appendingPathComponent("BiliPai-Clip-\(Int(Date().timeIntervalSince1970)).mp4")
            let startAt = min(max(0, start), max(0, totalDuration - 1))
            let duration = min(max(1, clipDuration), max(1, totalDuration - startAt))
            try await ClipExporter.export(videoURL: videoFile, audioURL: audioFile, start: startAt, duration: duration, to: output) { [weak self] value in
                Task { @MainActor in self?.progress = 0.4 + value * 0.6 }
            }
            outputURL = output
            stage = "导出完成"
            progress = 1
        } catch {
            errorMessage = error.localizedDescription
        }
        exporting = false
    }

    private func fetch(_ urlString: String, to destination: URL) async throws {
        guard let url = URL(string: urlString) else { throw BiliError.transport("无效素材地址") }
        var req = URLRequest(url: url)
        headers.forEach { req.setValue($0.value, forHTTPHeaderField: $0.key) }
        let (temp, response) = try await URLSession.shared.download(for: req)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw BiliError.transport("下载素材失败")
        }
        try? FileManager.default.removeItem(at: destination)
        try FileManager.default.moveItem(at: temp, to: destination)
    }
}

struct ClipStudioSheet: View {
    @StateObject private var model: ClipStudioModel
    @State private var showShare = false
    @State private var saveStatus: String?
    @Environment(\.dismiss) private var dismiss

    init(videoURL: String, audioURL: String?, title: String, currentTime: TimeInterval, totalDuration: TimeInterval, cookie: String) {
        _model = StateObject(wrappedValue: ClipStudioModel(videoURL: videoURL, audioURL: audioURL, title: title, currentTime: currentTime, totalDuration: totalDuration, cookie: cookie))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("片段范围") {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("起点：\(timeText(model.start))").font(.subheadline)
                        Slider(value: $model.start, in: 0...max(1, model.totalDuration - 1))
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        Text("时长：\(Int(model.clipDuration)) 秒").font(.subheadline)
                        Slider(value: $model.clipDuration, in: 5...max(5, min(180, model.totalDuration)), step: 5)
                    }
                    Text("视频总时长约 \(timeText(model.totalDuration))").font(.caption).foregroundStyle(.secondary)
                }
                Section("导出") {
                    if model.exporting {
                        ProgressView(value: model.progress)
                        Text(model.stage).font(.caption).foregroundStyle(.secondary)
                    } else if let outputURL = model.outputURL {
                        Button("分享片段") { showShare = true }
                        Button {
                            Task {
                                do {
                                    try await ImageSaveHelper.saveVideo(outputURL)
                                    saveStatus = "片段已保存到相册"
                                } catch { saveStatus = error.localizedDescription }
                            }
                        } label: {
                            Label("保存片段到相册", systemImage: "square.and.arrow.down")
                        }
                        if let saveStatus { Text(saveStatus).font(.caption).foregroundStyle(.secondary) }
                    }
                    if let error = model.errorMessage {
                        Text(error).font(.caption).foregroundStyle(.orange)
                    }
                }
            }
            .navigationTitle("视频截取")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("关闭") { dismiss() } }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("导出片段") { Task { await model.export() } }.disabled(model.exporting)
                }
            }
            .sheet(isPresented: $showShare) {
                if let url = model.outputURL { ShareSheet(items: [url]) }
            }
        }
    }

    private func timeText(_ t: TimeInterval) -> String {
        let total = Int(max(0, t.isFinite ? t : 0))
        return String(format: "%02d:%02d", total / 60, total % 60)
    }
}