import Foundation

/// 支持断点续传的单文件下载器（URLSessionDownloadDelegate）
/// 适配上游 ResumableAssetDownloader：暂停时保留 resumeData，恢复时从断点继续
final class ResumableFileDownloader: NSObject, URLSessionDownloadDelegate {
    private var session: URLSession!
    private var task: URLSessionDownloadTask?
    private var destination: URL?
    private var onProgress: ((Double) -> Void)?
    private var continuation: CheckedContinuation<Void, Error>?
    /// 暂停后由系统生成的续传数据
    private(set) var resumeData: Data?
    private let progressGate = DownloadProgressUpdateGate()

    override init() {
        super.init()
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        config.timeoutIntervalForResource = 3600
        let wifiOnly = UserDefaults.standard.object(forKey: "bilipai.download.wifiOnly") as? Bool ?? false
        config.allowsCellularAccess = !wifiOnly
        session = URLSession(configuration: config, delegate: self, delegateQueue: nil)
    }

    /// 开始或继续下载；resumeData 非空时走断点续传，否则按 URL 新建任务
    func download(urlString: String, headers: [String: String], resumeData: Data?, destination: URL, onProgress: @escaping (Double) -> Void) async throws {
        guard let url = URL(string: urlString) else { throw BiliError.transport("无效下载地址") }
        self.destination = destination
        self.onProgress = onProgress
        self.resumeData = nil
        let newTask: URLSessionDownloadTask
        if let resumeData {
            newTask = session.downloadTask(withResumeData: resumeData)
        } else {
            var req = URLRequest(url: url)
            headers.forEach { req.setValue($0.value, forHTTPHeaderField: $0.key) }
            newTask = session.downloadTask(with: req)
        }
        task = newTask
        try await withCheckedThrowingContinuation { (cont: CheckedContinuation<Void, Error>) in
            self.continuation = cont
            newTask.resume()
        }
    }

    /// 暂停并生成续传数据
    func pause() {
        task?.cancel(byProducingResumeData: { [weak self] data in
            self?.resumeData = data
        })
    }

    /// 取消（不保留续传数据）
    func cancel() {
        task?.cancel()
    }

    // MARK: - URLSessionDownloadDelegate
    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didWriteData bytesWritten: Int64, totalBytesWritten: Int64, totalBytesExpectedToWrite: Int64) {
        guard totalBytesExpectedToWrite > 0 else { return }
        progressGate.emit(downloadedBytes: totalBytesWritten, totalBytes: totalBytesExpectedToWrite) { [weak self] downloaded, total in
            let value = DownloadProgressPolicy.sanitize(Double(downloaded) / Double(total))
            DispatchQueue.main.async { self?.onProgress?(value) }
        }
    }

    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didFinishDownloadingTo location: URL) {
        guard let destination else {
            finish(.failure(BiliError.transport("下载目标缺失")))
            return
        }
        do {
            try? FileManager.default.removeItem(at: destination)
            try FileManager.default.moveItem(at: location, to: destination)
            finish(.success(()))
        } catch {
            finish(.failure(error))
        }
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        if let error { finish(.failure(error)) }
    }

    private func finish(_ result: Result<Void, Error>) {
        guard let cont = continuation else { return }
        continuation = nil
        task = nil
        switch result {
        case .success: cont.resume()
        case .failure(let error): cont.resume(throwing: error)
        }
    }
}