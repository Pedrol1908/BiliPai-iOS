import Foundation

/// 上游 profile/ProfileAccountHeader.kt 的 Swift 对照：个人主页顶图解析（图片集合非空优先；否则日/夜间图按主题选择，回退标 filterForTheme）。
struct ProfileHeaderImageCandidate: Equatable {
    var fullCover: String
    var header: String
    var verticalBias: Float = 0
}

struct ProfileAccountHeaderPhoto: Equatable {
    var header: String
    var fullCover: String
    var verticalBias: Float = 0
    var filterForTheme: Bool = false
}

struct ProfileHeaderImagesInput: Equatable {
    var candidates: [ProfileHeaderImageCandidate] = []
    var imgUrl: String = ""
    var nightImgUrl: String = ""
}

private func normalizeProfilePhotoUrl(_ raw: String) -> String {
    let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.isEmpty { return "" }
    if trimmed.hasPrefix("//") { return "https:" + trimmed }
    if trimmed.lowercased().hasPrefix("http://") { return "https://" + trimmed.dropFirst(7) }
    return trimmed
}

func resolveProfileAccountHeaderPhotos(_ images: ProfileHeaderImagesInput?, isDarkTheme: Bool) -> [ProfileAccountHeaderPhoto] {
    guard let images = images else { return [] }
    var collection: [ProfileAccountHeaderPhoto] = []
    for item in images.candidates {
        let fullCover = normalizeProfilePhotoUrl(item.fullCover)
        let header = normalizeProfilePhotoUrl(item.header).isEmpty ? fullCover : normalizeProfilePhotoUrl(item.header)
        if header.isEmpty { continue }
        collection.append(ProfileAccountHeaderPhoto(header: header, fullCover: fullCover.isEmpty ? header : fullCover, verticalBias: item.verticalBias, filterForTheme: false))
    }
    if !collection.isEmpty { return collection }
    let day = normalizeProfilePhotoUrl(images.imgUrl)
    let night = normalizeProfilePhotoUrl(images.nightImgUrl)
    let photo = isDarkTheme ? (night.isEmpty ? day : night) : day
    return photo.isEmpty ? [] : [ProfileAccountHeaderPhoto(header: photo, fullCover: photo, filterForTheme: true)]
}