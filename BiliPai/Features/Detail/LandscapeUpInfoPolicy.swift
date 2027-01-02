import Foundation

/// 上游 video/ui/overlay/LandscapeUpInfo.kt 的 Swift 对照：横屏左上角 UP 主信息（圆形头像 + 单行省略昵称、卡片容器承载）。
struct LandscapeUpInfoSpec: Equatable {
    var avatarUrl: String
    var upName: String
    var avatarCircular: Bool = true
    var nameMaxLines: Int = 1
    var nameTruncationMode: String = "tail"
    var containerLevel: String = "Card"
}

func resolveLandscapeUpInfoSpec(avatarUrl: String, upName: String) -> LandscapeUpInfoSpec {
    let name = upName.trimmingCharacters(in: .whitespacesAndNewlines)
    return LandscapeUpInfoSpec(avatarUrl: avatarUrl, upName: name.isEmpty ? "UP主" : name)
}

func shouldShowLandscapeUpInfo(hasUpName: Bool, hasAvatarUrl: Bool) -> Bool { hasUpName || hasAvatarUrl }