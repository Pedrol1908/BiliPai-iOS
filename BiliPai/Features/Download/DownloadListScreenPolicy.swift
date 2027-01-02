import Foundation

/// 上游 download/DownloadListScreen.kt 的 Swift 对照：下载列表存储字节格式化（0 B / KB 0 位 / MB 1 位 / GB 2 位小数）。
func formatDownloadStorageBytesSpec(bytes: Int64) -> String {
    if bytes <= 0 { return "0 B" }
    let kb = Double(bytes) / 1024.0
    let mb = kb / 1024.0
    let gb = mb / 1024.0
    if gb >= 1.0 { return String(format: "%.2f GB", gb) }
    if mb >= 1.0 { return String(format: "%.1f MB", mb) }
    if kb >= 1.0 { return String(format: "%.0f KB", kb) }
    return "\(bytes) B"
}