import Foundation

/// 上游 DownloadCleanupPolicy.kt 的 Swift 对照：删除任务时同时清理视频、音频、封面与续传临时文件。
struct DownloadCleanupTargets: Equatable {
    let filePaths: [String]
    let taskDirectoryPath: String
}

enum DownloadCleanupPolicy {
    static func resolve(record: DownloadRecord, taskDirectoryPath: String, resumeDirectoryPath: String? = nil) -> DownloadCleanupTargets {
        let directory = URL(fileURLWithPath: taskDirectoryPath, isDirectory: true)
        let id = record.id
        let extensionName = record.audioPath != nil && record.sourceVideoURL == nil ? "m4a" : "mp4"
        var paths = Set<String>()

        func add(_ url: URL) { paths.insert(url.standardizedFileURL.path) }

        [
            "\(id)_video.m4s",
            "\(id)_audio.m4s",
            "\(id)_audio_track.m4a",
            "\(id).\(extensionName)",
            "\(id)_cover.jpg"
        ].forEach { add(directory.appendingPathComponent($0)) }

        if !record.videoPath.isEmpty {
            add(directory.appendingPathComponent(record.videoPath))
        }
        if let audioPath = record.audioPath, !audioPath.isEmpty {
            add(directory.appendingPathComponent(audioPath))
        }
        if let resumeDirectoryPath, !resumeDirectoryPath.isEmpty {
            let resumeDirectory = URL(fileURLWithPath: resumeDirectoryPath, isDirectory: true)
            add(resumeDirectory.appendingPathComponent("\(id)-video.data"))
            add(resumeDirectory.appendingPathComponent("\(id)-audio.data"))
        }

        if let names = try? FileManager.default.contentsOfDirectory(atPath: taskDirectoryPath) {
            for name in names where name.hasPrefix("\(id)_") {
                if name.hasSuffix(".part") || name.hasSuffix(".source") || name.contains(".part.chunk") {
                    add(directory.appendingPathComponent(name))
                }
            }
        }

        return DownloadCleanupTargets(filePaths: paths.sorted(), taskDirectoryPath: directory.standardizedFileURL.path)
    }
}
