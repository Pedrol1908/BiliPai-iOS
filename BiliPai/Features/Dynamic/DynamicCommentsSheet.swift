import SwiftUI

/// 动态评论（适配上游 DynamicCommentPreviewApi 的 Web 等效：/x/v2/reply type=17）
struct DynamicCommentsSheet: View {
    let entry: DynamicEntry
    let api: BiliAPI
    let vault: CredentialVault
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                if let oid = entry.numericID, oid > 0 {
                    CommentSection(api: api, vault: vault, aid: oid, type: 17, contextTitle: "动态评论")
                        .padding(14)
                } else {
                    FeedStateView(message: "该动态缺少评论 ID", retry: nil)
                }
            }
            .navigationTitle("动态评论")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("完成") { dismiss() } } }
        }
    }
}