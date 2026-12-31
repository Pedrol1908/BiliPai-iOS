import Foundation

/// 上游 InMemoryDashManifest.kt 的 Swift 对照：内存 DASH 清单标识与独立读取数据源。
enum InMemoryDashManifest {
    static let manifestURI = "memory://bilipai/adaptive.mpd"

    final class DataSource {
        private let bytes: Data
        private var offset = 0
        init(manifest: String) { bytes = Data(manifest.utf8) }
        func open() { offset = 0 }
        func read(maxLength: Int) -> Data? {
            guard offset < bytes.count else { return nil }
            let end = min(offset + maxLength, bytes.count)
            let chunk = bytes.subdata(in: offset..<end)
            offset = end
            return chunk
        }
    }

    static func makeDataSource(manifest: String) -> DataSource { DataSource(manifest: manifest) }
}