import SwiftUI

/// 评论举报弹窗（对齐上游 reportReply / x/v2/reply/report）
struct CommentReportSheet: View {
    let comment: CommentReply
    let aid: Int
    let type: Int
    let api: BiliAPI
    @State private var reason = 1
    @State private var detail = ""
    @State private var submitting = false
    @State private var status: String?
    @State private var errorMessage: String?
    @Environment(\.dismiss) private var dismiss

    private let reasons: [(Int, String)] = [
        (1, "垃圾广告"), (2, "色情低俗"), (3, "政治敏感"), (4, "人身攻击"),
        (5, "引战"), (6, "剧透"), (7, "违法信息"), (8, "其他")
    ]

    var body: some View {
        NavigationStack {
            Form {
                Section("举报评论") {
                    Text((comment.member?.uname ?? "用户") + "：" + (comment.content?.message ?? ""))
                        .font(.footnote).foregroundStyle(.secondary).lineLimit(3)
                }
                Section("举报原因") {
                    ForEach(reasons, id: \.0) { item in
                        Button {
                            reason = item.0
                        } label: {
                            HStack {
                                Text(item.1).foregroundStyle(.primary)
                                Spacer()
                                if reason == item.0 {
                                    Image(systemName: "checkmark").foregroundStyle(BiliPalette.rose)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                Section("补充说明（可选）") {
                    TextField("填写举报说明", text: $detail, axis: .vertical).lineLimit(2...5)
                }
                if let errorMessage {
                    Section { Text(errorMessage).font(.caption).foregroundStyle(.orange) }
                }
                if let status {
                    Section { Text(status).font(.caption).foregroundStyle(.green) }
                }
            }
            .navigationTitle("举报评论")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("取消") { dismiss() } }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Task { await submit() }
                    } label: {
                        if submitting { ProgressView() } else { Text("提交").bold() }
                    }
                    .disabled(submitting)
                }
            }
        }
    }

    private func submit() async {
        guard let rpid = comment.rpid?.value, rpid > 0 else { errorMessage = "缺少评论 ID"; return }
        submitting = true
        errorMessage = nil
        status = nil
        do {
            _ = try await api.reportComment(aid: aid, rpid: rpid, reason: reason, content: detail.trimmingCharacters(in: .whitespacesAndNewlines), type: type)
            status = "举报已提交，感谢反馈"
        } catch {
            errorMessage = error.localizedDescription
        }
        submitting = false
    }
}
