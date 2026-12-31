import Foundation
import CryptoKit

/// 上游 DownloadTrackIntegrity.kt 的 Swift 对照：下载轨道大小/SHA-256 校验（媒体轨可读性由 AVFoundation 侧校验）。
enum DownloadTrackIntegrityError: Error, Equatable {
    case sizeMismatch, fileChanged, ioError
}

struct VerifiedDownloadTrack: Equatable {
    let totalBytes: Int64
    let segmentCount: Int
    let sha256: String
}

enum DownloadTrackIntegrityPolicy {
    static func verifyDownloadTrackDigest(data: Data, kind: DownloadAssetKind, expectedBytes: Int64, expectedSha256: String?) throws -> String {
        if expectedBytes <= 0 || Int64(data.count) != expectedBytes { throw DownloadTrackIntegrityError.sizeMismatch }
        let digest = SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
        if let expected = expectedSha256, digest != expected { throw DownloadTrackIntegrityError.fileChanged }
        return digest
    }

    static func verifyDownloadTrackDigest(fileURL: URL, kind: DownloadAssetKind, expectedBytes: Int64, expectedSha256: String?) throws -> String {
        guard let data = try? Data(contentsOf: fileURL) else { throw DownloadTrackIntegrityError.ioError }
        return try verifyDownloadTrackDigest(data: data, kind: kind, expectedBytes: expectedBytes, expectedSha256: expectedSha256)
    }
}