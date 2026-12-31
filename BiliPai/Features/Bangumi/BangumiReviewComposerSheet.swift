import SwiftUI

/// 写/编辑番剧短评弹窗（对齐上游 postBangumiShortReview / modifyBangumiShortReview）
struct BangumiReviewComposerSheet: View {
    let api: BiliAPI
    let mediaID: Int
    let existing: BangumiReviewItem?
    let onSaved: () -> Void
    @State private var score: Int
    @State private var content: String
    @State private var shareFeed = false
    @State private var saving = false
    @State private var errorMessage: String?
    @Environment(\.dismiss) private var dismiss

    init(api: BiliAPI, mediaID: Int, existing: BangumiReviewItem?, onSaved: @escaping () -> Void) {
        self.api = api
        self.mediaID = mediaID
        self.existing = existing
        self.onSaved = onSaved
        _score = State(initialValue: existing?.score?.value ?? 8)
        _content = State(initialValue: existing?.content ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("评分") {
                    Stepper("评分：\(score) 分", value: $score, in: 2...10)
                    HStack(spacing: 4) {
                        ForEach(2...10, id: \.self) { value in
                            Image(systemName: value <= score ? "star.fill" : "star")
                                .font(.caption)
                                .foregroundStyle(value <= score ? Color.yellow : Color.secondary)
                                .onTapGesture { score = value }
                        }
                    }
                }
                Section("短评内容") {
                    TextEditor(text: $content)
                        .frame(minHeight: 120)
                        .font(.subheadline)
                }
                if existing == nil {
                    Section {
                        Toggle("同步到动态", isOn: $shareFeed)
                    }
                }
                if let errorMessage {
                    Section {
                        Text(errorMessage).font(.caption).foregroundStyle(.orange)
                    }
                }
            }
            .navigationTitle(existing == nil ? "写短评" : "编辑短评")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("取消") { dismiss() } }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { save() } label: {
                        if saving { ProgressView() } else { Text(existing == nil ? "发布" : "保存").bold() }
                    }
                    .disabled(saving)
                }
            }
        }
    }

    private func save() {
        let trimmed = content.trimmingCharacters(in: .whitespacesAndNewlines)
        guard mediaID > 0 else { errorMessage = "缺少番剧 media_id"; return }
        guard !trimmed.isEmpty else { errorMessage = "请输入短评内容"; return }
        saving = true
        errorMessage = nil
        Task {
            do {
                if let existing, let reviewID = existing.reviewId?.value {
                    _ = try await api.modifyBangumiShortReview(mediaID: mediaID, reviewID: reviewID, score: score, content: trimmed)
                } else {
                    _ = try await api.postBangumiShortReview(mediaID: mediaID, score: score, content: trimmed, shareFeed: shareFeed)
                }
                saving = false
                onSaved()
                dismiss()
            } catch {
                saving = false
                errorMessage = error.localizedDescription
            }
        }
    }
}
