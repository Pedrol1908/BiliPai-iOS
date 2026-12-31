import SwiftUI
import UIKit

/// 评论分享卡片（ImageRenderer 输出图片）
struct CommentShareCard: View {
    let comment: CommentReply
    let contextTitle: String

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.98, green: 0.85, blue: 0.88), Color(red: 0.86, green: 0.9, blue: 0.99)],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Image(systemName: "quote.opening").font(.title).foregroundStyle(.white.opacity(0.9))
                    Spacer()
                    Text("BiliPai 评论").font(.caption2.weight(.semibold)).foregroundStyle(.white.opacity(0.9))
                }
                Text(comment.content?.message ?? "")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(.white)
                    .lineLimit(7)
                    .minimumScaleFactor(0.7)
                Spacer(minLength: 0)
                HStack(spacing: 8) {
                    Circle().fill(.white.opacity(0.3)).frame(width: 28, height: 28)
                        .overlay(Text(String((comment.member?.uname ?? "用").prefix(1))).font(.caption.weight(.bold)).foregroundStyle(.white))
                    VStack(alignment: .leading, spacing: 1) {
                        Text(comment.member?.uname ?? "用户").font(.caption.weight(.semibold)).foregroundStyle(.white)
                        if !contextTitle.isEmpty {
                            Text(contextTitle).font(.caption2).foregroundStyle(.white.opacity(0.8)).lineLimit(1)
                        }
                    }
                }
            }
            .padding(24)
        }
        .frame(width: 360, height: 360)
        .clipShape(RoundedRectangle(cornerRadius: 28))
    }
}

/// 评论分享图预览/分享/保存弹窗
struct CommentShareImageSheet: View {
    let comment: CommentReply
    let contextTitle: String
    @State private var image: UIImage?
    @State private var status: String?
    @State private var showShare = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                if let image {
                    Image(uiImage: image).resizable().scaledToFit()
                        .frame(maxHeight: 380)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                } else {
                    ProgressView().tint(BiliPalette.rose).frame(height: 360)
                }
                HStack(spacing: 12) {
                    Button {
                        showShare = true
                    } label: {
                        Label("分享图片", systemImage: "square.and.arrow.up")
                    }
                    .buttonStyle(.borderedProminent).tint(BiliPalette.rose)
                    .disabled(image == nil)
                    Button {
                        guard let image else { return }
                        Task {
                            do {
                                try await ImageSaveHelper.saveImage(image)
                                status = "已保存到相册"
                            } catch { status = error.localizedDescription }
                        }
                    } label: {
                        Label("保存到相册", systemImage: "square.and.arrow.down")
                    }
                    .buttonStyle(.bordered)
                    .disabled(image == nil)
                }
                if let status { Text(status).font(.caption).foregroundStyle(.secondary) }
                Spacer()
            }
            .padding(16)
            .navigationTitle("评论分享图")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("完成") { dismiss() } } }
            .task { render() }
            .sheet(isPresented: $showShare) {
                if let image { ShareSheet(items: [image]) }
            }
        }
    }

    private func render() {
        guard image == nil else { return }
        let renderer = ImageRenderer(content: CommentShareCard(comment: comment, contextTitle: contextTitle))
        renderer.scale = 3
        renderer.proposedSize = ProposedViewSize(width: 360, height: 360)
        image = renderer.uiImage
    }
}
