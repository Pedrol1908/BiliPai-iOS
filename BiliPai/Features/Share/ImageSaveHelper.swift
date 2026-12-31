import Foundation
import UIKit
import Photos

enum ImageSaveError: LocalizedError {
    case invalidURL
    case invalidImage
    case denied

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "图片地址无效"
        case .invalidImage: return "图片下载或解析失败"
        case .denied: return "未获得相册写入权限，请在系统设置中开启"
        }
    }
}

/// 保存远程图片到系统相册（视频/直播封面保存）
enum ImageSaveHelper {
    static func saveRemoteImage(_ urlString: String) async throws {
        guard let url = URL(string: urlString), !urlString.isEmpty else { throw ImageSaveError.invalidURL }
        let (data, _) = try await URLSession.shared.data(from: url)
        guard let image = UIImage(data: data) else { throw ImageSaveError.invalidImage }
        try await saveImage(image)
    }

    static func saveVideo(_ url: URL) async throws {
        let status = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        guard status == .authorized || status == .limited else { throw ImageSaveError.denied }
        try await PHPhotoLibrary.shared().performChanges {
            PHAssetChangeRequest.creationRequestForAssetFromVideo(atFileURL: url)
        }
    }

    static func saveImage(_ image: UIImage) async throws {
        let status = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        guard status == .authorized || status == .limited else { throw ImageSaveError.denied }
        try await PHPhotoLibrary.shared().performChanges {
            PHAssetChangeRequest.creationRequestForAsset(from: image)
        }
    }
}
