import Foundation

/// 上游 video/screen/VideoDetailBodyUpdates.kt 的 Swift 对照：正文壳只接收评论标题投影与下载进度；回复、分页和点赞集合只由评论页消费。
struct CommentBodyChromeProjection: Equatable {
    var replyCount: String = ""
    var replyCountSubject: String = ""
    var replyCountIsAuthoritative: Bool = false
    var sortMode: String = "hot"
}

func projectCommentBodyChrome(replyCount: String, replyCountSubject: String, replyCountIsAuthoritative: Bool, sortMode: String) -> CommentBodyChromeProjection {
    CommentBodyChromeProjection(replyCount: replyCount, replyCountSubject: replyCountSubject, replyCountIsAuthoritative: replyCountIsAuthoritative, sortMode: sortMode)
}

/// 正文壳投影相等时不应触发正文重组。
func shouldRecomposeVideoDetailBody(previous: CommentBodyChromeProjection, next: CommentBodyChromeProjection, downloadProgressChanged: Bool) -> Bool {
    previous != next || downloadProgressChanged
}

func shouldMountFullCommentPayload(isCommentPageMounted: Bool) -> Bool { isCommentPageMounted }