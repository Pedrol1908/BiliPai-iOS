import Foundation
import CryptoKit

/// 上游 settings/update/AppBuildVerificationRuntime.kt 的 Swift 对照：已安装构建溯源信息、安装包 SHA-256 计算与按源路径缓存。
struct InstalledAppBuildProvenance: Equatable {
    let versionName: String
    let commitSha: String
    let gitRef: String
    let workflowRunId: String
    let workflowRunUrl: String
    let releaseTag: String
}

func readInstalledAppBuildProvenance(values: [String: String]) -> InstalledAppBuildProvenance {
    func value(_ key: String) -> String { values[key] ?? "" }
    return InstalledAppBuildProvenance(
        versionName: value("VERSION_NAME"),
        commitSha: value("BUILD_COMMIT_SHA"),
        gitRef: value("BUILD_GIT_REF"),
        workflowRunId: value("BUILD_WORKFLOW_RUN_ID"),
        workflowRunUrl: value("BUILD_WORKFLOW_RUN_URL"),
        releaseTag: value("BUILD_RELEASE_TAG")
    )
}

final class InstalledApkDigestCache {
    static let shared = InstalledApkDigestCache()
    private let lock = NSLock()
    private var cachedSourcePath: String?
    private var cachedSha256: String?

    func sha256(sourcePath: String?) -> String? {
        guard let sourcePath, !sourcePath.isEmpty else { return nil }
        lock.lock()
        if cachedSourcePath == sourcePath, let cached = cachedSha256 {
            lock.unlock()
            return cached
        }
        lock.unlock()
        guard let digest = InstalledApkDigestCache.sha256File(path: sourcePath) else { return nil }
        lock.lock()
        cachedSourcePath = sourcePath
        cachedSha256 = digest
        lock.unlock()
        return digest
    }

    func clearForTesting() {
        lock.lock()
        cachedSourcePath = nil
        cachedSha256 = nil
        lock.unlock()
    }

    static func sha256File(path: String) -> String? {
        guard let handle = try? FileHandle(forReadingFrom: URL(fileURLWithPath: path)) else { return nil }
        defer { try? handle.close() }
        var hasher = SHA256()
        while true {
            let chunk: Data
            do {
                chunk = try handle.read(upToCount: 64 * 1024) ?? Data()
            } catch {
                return nil
            }
            if chunk.isEmpty { break }
            hasher.update(data: chunk)
        }
        return hasher.finalize().map { String(format: "%02x", $0) }.joined()
    }
}