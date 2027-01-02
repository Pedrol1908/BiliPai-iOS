import Foundation

/// 上游 message/ChatViewModel.kt 的 Swift 对照：私信会话状态（图片上限 15MiB、视频预览缓存 128 条、账号切换重置、最小 seqno 与已加载标记）。
let CHAT_MAX_PRIVATE_IMAGE_BYTES: Int64 = 15 * 1024 * 1024
let CHAT_VIDEO_PREVIEW_CACHE_MAX_ENTRIES = 128

struct ChatUiStateSpec: Equatable {
    var accountMid: Int64
    var isLoading: Bool
    var isSending: Bool
    var isUploadingImage: Bool
    var isLoadingMore: Bool
    var messageCount: Int
    var hasMore: Bool
    var minSeqno: Int64
    var messagesLoaded: Bool
    var scrollToLatestVersion: Int64
    var errorMessage: String?
    var refreshError: String?
    var loadMoreError: String?
    var videoPreviewCount: Int
}

func isChatImageWithinLimit(_ bytes: Int64) -> Bool { bytes > 0 && bytes <= CHAT_MAX_PRIVATE_IMAGE_BYTES }

func shouldCacheChatVideoPreview(currentEntries: Int) -> Bool { currentEntries < CHAT_VIDEO_PREVIEW_CACHE_MAX_ENTRIES }

func resolveChatUiStateSpec(accountMid: Int64, messageCount: Int, hasMore: Bool, minSeqno: Int64, messagesLoaded: Bool, scrollToLatestVersion: Int64, errorMessage: String?, refreshError: String?, loadMoreError: String?) -> ChatUiStateSpec {
    func nonEmpty(_ value: String?) -> String? {
        let trimmed = value?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return trimmed.isEmpty ? nil : trimmed
    }
    return ChatUiStateSpec(accountMid: accountMid, isLoading: false, isSending: false, isUploadingImage: false, isLoadingMore: false, messageCount: max(messageCount, 0), hasMore: hasMore, minSeqno: max(minSeqno, 0), messagesLoaded: messagesLoaded, scrollToLatestVersion: scrollToLatestVersion, errorMessage: nonEmpty(errorMessage), refreshError: nonEmpty(refreshError), loadMoreError: nonEmpty(loadMoreError), videoPreviewCount: 0)
}