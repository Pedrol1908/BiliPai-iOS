import Foundation

// MARK: - 动态图片上传（适配上游 UploadCommentImageResponse / DynamicCreatePic）
struct DynamicUploadImageData: Codable {
    let imageUrl: String?
    let imageWidth: Int?
    let imageHeight: Int?
    let imgSize: Double?
}
