import Foundation

/// 上游 dynamic/components/OriginalImageFile.kt 的 Swift 对照：原图字节先落盘再预览/分区解码/保存（复用磁盘缓存快照、临时文件在结束或取消时删除、不整图驻留内存）。
let ORIGINAL_IMAGE_TEMP_PREFIX = "original_image_"
let ORIGINAL_IMAGE_TEMP_SUFFIX = ".bin"

func resolveOriginalImageTempFileName() -> String { "\(ORIGINAL_IMAGE_TEMP_PREFIX)temp\(ORIGINAL_IMAGE_TEMP_SUFFIX)" }

enum OriginalImageSourceKind: String, Equatable { case localFile, contentUri, remoteHttp }

func resolveOriginalImageSourceKind(_ url: String) -> OriginalImageSourceKind {
    let lower = url.lowercased()
    if lower.hasPrefix("file://") { return .localFile }
    if lower.hasPrefix("content://") { return .contentUri }
    return .remoteHttp
}

func shouldReuseCachedOriginalImageFile(hasDiskSnapshot: Bool) -> Bool { hasDiskSnapshot }
func shouldDeleteOriginalImageTempFileAfterBlock() -> Bool { true }
func shouldLoadFullOriginalImageIntoMemoryForSave() -> Bool { false }