import SwiftUI
import UIKit

/// 视频分享面板（复制链接/复制标题和链接/系统分享）
struct VideoShareOptionsSheet: View {
    let api: BiliAPI
    let vault: CredentialVault
    let bvid: String
    let aid: Int?
    let title: String
    let coverURL: String?
    let author: String?
    let authorID: Int?
    let onSystemShare: () -> Void
    @State private var hint: String?
    @State private var showMessageShare = false
    @State private var showDynamicComposer = false
    @Environment(\.dismiss) private var dismiss

    private var urlString: String { VideoShare.url(bvid: bvid).absoluteString }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack(spacing: 12) {
                        PosterImage(url: coverURL, ratio: 16.0 / 9.0, cornerRadius: 10).frame(width: 120)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(title).font(.subheadline.weight(.semibold)).lineLimit(2)
                            Text(urlString).font(.caption2).foregroundStyle(.secondary).lineLimit(1)
                        }
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .glassSurface(radius: 14)
                    VStack(spacing: 10) {
                        shareAction("复制链接", icon: "link") {
                            UIPasteboard.general.string = urlString
                            hint = "链接已复制"
                        }
                        shareAction("复制标题和链接", icon: "doc.on.doc") {
                            UIPasteboard.general.string = "\(title)\n\(urlString)"
                            hint = "标题和链接已复制"
                        }
                        if let coverURL, !coverURL.isEmpty {
                            shareAction("保存封面到相册", icon: "square.and.arrow.down") {
                                hint = "正在保存封面…"
                                Task {
                                    do {
                                        try await ImageSaveHelper.saveRemoteImage(coverURL)
                                        hint = "封面已保存到相册"
                                    } catch {
                                        hint = error.localizedDescription
                                    }
                                }
                            }
                        }
                        shareAction("分享到私信", icon: "paperplane") {
                            showMessageShare = true
                        }
                        shareAction("分享到动态", icon: "square.and.pencil") {
                            showDynamicComposer = true
                        }
                        shareAction("系统分享", icon: "square.and.arrow.up") {
                            dismiss()
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { onSystemShare() }
                        }
                    }
                    if let hint {
                        Text(hint).font(.caption.weight(.semibold)).foregroundStyle(BiliPalette.rose)
                    }
                }
                .padding(16)
            }
            .navigationTitle("分享视频")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("完成") { dismiss() } } }
        }
        .presentationDetents([.medium, .large])
        .sheet(isPresented: $showMessageShare) {
            VideoShareToMessageSheet(api: api, vault: vault, bvid: bvid, aid: aid, title: title, coverURL: coverURL, author: author, authorID: authorID)
        }
        .sheet(isPresented: $showDynamicComposer) {
            DynamicComposerSheet(api: api, vault: vault, initialText: "\(title)\n\(urlString)") { hint = "已发布动态" }
        }
    }

    private func shareAction(_ title: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: icon).foregroundStyle(BiliPalette.rose)
                Text(title).font(.subheadline.weight(.semibold))
                Spacer()
                Image(systemName: "chevron.right").font(.caption2).foregroundStyle(.secondary)
            }
            .padding(12)
            .glassSurface(radius: 12)
        }
        .buttonStyle(.plain)
    }
}
