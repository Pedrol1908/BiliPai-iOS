import Foundation

/// 上游 profile/WallpaperImageImport.kt 的 Swift 对照：壁纸图片导入（授权有效期内复制到自有目录；按解码 MIME 决定扩展名；解码宽高 >0 才算有效；失败清理半成品）。
func resolveWallpaperImageExtension(mimeType: String?) -> String {
    switch (mimeType ?? "").lowercased() {
    case "image/gif": return "gif"
    case "image/webp": return "webp"
    case "image/png": return "png"
    case "image/jpeg", "image/jpg": return "jpg"
    default: return "jpg"
    }
}

func isValidWallpaperDecodedBounds(width: Int, height: Int) -> Bool { width > 0 && height > 0 }

struct WallpaperImportSpec: Equatable {
    var sourceExtension: String
    var targetExtension: String
    var copiesWhilePickerGrantValid: Bool = true
    var cleansPartialFileOnFailure: Bool = true
    var validatesDecodeBounds: Bool = true
}

func resolveWallpaperImportSpec(decodedMimeType: String?, width: Int, height: Int) -> WallpaperImportSpec? {
    guard isValidWallpaperDecodedBounds(width: width, height: height) else { return nil }
    return WallpaperImportSpec(sourceExtension: resolveWallpaperImageExtension(mimeType: decodedMimeType), targetExtension: resolveWallpaperImageExtension(mimeType: decodedMimeType))
}

func shouldDeletePartialWallpaperFileOnFailure() -> Bool { true }