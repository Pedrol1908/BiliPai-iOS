import Foundation

/// 上游 video/screen/TabletOwnerUploadsPane.kt 的 Swift 对照：平板 UP 主投稿分页（按 mid 加载、当前播放高亮、加载/错误重试/空态、每页 30 条累加去重）。
struct TabletOwnerUploadsPaneSpec: Equatable {
    var mid: Int64
    var isLoading: Bool
    var isLoadingMore: Bool
    var error: String?
    var items: [String]
    var currentPlayingBvid: String?
    var hasMore: Bool
    var showsEmptyState: Bool
    var canRetry: Bool
}

func resolveTabletOwnerUploadsPaneSpec(mid: Int64, isLoading: Bool, isLoadingMore: Bool, error: String?, items: [String], currentPlayingBvid: String?, hasMore: Bool) -> TabletOwnerUploadsPaneSpec {
    let trimmedError = error?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let showing = trimmedError.isEmpty ? nil : trimmedError
    return TabletOwnerUploadsPaneSpec(mid: mid, isLoading: isLoading, isLoadingMore: isLoadingMore, error: showing, items: items, currentPlayingBvid: currentPlayingBvid, hasMore: hasMore, showsEmptyState: !isLoading && showing == nil && items.isEmpty, canRetry: showing != nil || (items.isEmpty && hasMore))
}

func resolveTabletOwnerUploadsPageSize() -> Int { 30 }