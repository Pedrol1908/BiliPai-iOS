import Foundation

/// 上游 settings/AssistantPersonalContextLoader.kt 的 Swift 对照：助手个人上下文加载（仅公开收藏夹、等待账号恢复并校验稳定身份、历史/点赞数据与取消透传）。
struct AssistantPersonalContextLoaderSpec: Equatable {
    var accountMid: Int64
    var includesPublicFavoriteFolders: Bool
    var includesPrivateFavoriteFolders: Bool = false
    var includesHistory: Bool
    var includesLikedVideos: Bool
    var requiresStableIdentity: Bool = true
    var purpose: String
}

func resolveAssistantPersonalContextLoaderSpec(expectedMid: Int64, actualMid: Int64, purpose: String) -> AssistantPersonalContextLoaderSpec? {
    guard expectedMid > 0, actualMid == expectedMid else { return nil }
    return AssistantPersonalContextLoaderSpec(accountMid: expectedMid, includesPublicFavoriteFolders: true, includesHistory: true, includesLikedVideos: true, purpose: purpose)
}

func shouldIncludeAssistantFavoriteFolder(isPrivate: Bool) -> Bool { !isPrivate }
func shouldPropagateAssistantPersonalContextCancellation() -> Bool { true }