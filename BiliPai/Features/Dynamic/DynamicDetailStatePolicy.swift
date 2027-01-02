import Foundation

/// 上游 dynamic/DynamicDetailViewModel.kt 的 Swift 对照：动态详情状态机（Loading/Success(item,isPreview,isUpdatingFavorite)/Error；导航条目持有不随子页重启；Opus 详情按需补拉）。
enum DynamicDetailUiState: Equatable {
    case loading
    case success(itemId: String, isPreview: Bool, isUpdatingFavorite: Bool)
    case error(message: String)
}

func shouldFetchOpusDetailForDynamicDetail(hasFullOpus: Bool, isPreview: Bool) -> Bool { !hasFullOpus || isPreview }

func resolveDynamicDetailSuccessState(itemId: String, isPreview: Bool, isUpdatingFavorite: Bool) -> DynamicDetailUiState {
    .success(itemId: itemId, isPreview: isPreview, isUpdatingFavorite: isUpdatingFavorite)
}

func resolveDynamicDetailErrorState(_ message: String?) -> DynamicDetailUiState {
    let trimmed = message?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return .error(message: trimmed.isEmpty ? "动态加载失败" : trimmed)
}

func shouldRestartDynamicDetailOnChildSpaceNavigation() -> Bool { false }