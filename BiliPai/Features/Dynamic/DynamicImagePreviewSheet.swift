import SwiftUI

struct DynamicImagePreviewItem: Identifiable {
    let id = UUID()
    let url: String
}

/// 动态图片全屏预览（支持保存到相册与系统分享图片链接）
struct DynamicImagePreviewSheet: View {
    let url: String
    @State private var saving = false
    @State private var hint: String?
    @State private var showShare = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()
                AsyncImage(url: URL(string: url)) { phase in
                    switch phase {
                    case .success(let image): image.resizable().scaledToFit()
                    case .failure:
                        VStack(spacing: 8) {
                            Image(systemName: "photo").font(.largeTitle).foregroundStyle(.white.opacity(0.6))
                            Text("图片加载失败").font(.caption).foregroundStyle(.white.opacity(0.6))
                        }
                    case .empty: ProgressView().tint(.white)
                    @unknown default: EmptyView()
                    }
                }
                if let hint {
                    Text(hint).font(.caption.weight(.semibold)).foregroundStyle(.white)
                        .padding(.horizontal, 14).padding(.vertical, 8)
                        .background(.black.opacity(0.65), in: Capsule())
                        .frame(maxHeight: .infinity, alignment: .bottom)
                        .padding(.bottom, 24)
                }
            }
            .navigationTitle("图片预览")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("完成") { dismiss() } }
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button { showShare = true } label: { Image(systemName: "square.and.arrow.up") }
                    Button {
                        guard !saving else { return }
                        saving = true
                        Task {
                            do {
                                try await ImageSaveHelper.saveRemoteImage(url)
                                hint = "已保存到相册"
                            } catch {
                                hint = error.localizedDescription
                            }
                            saving = false
                        }
                    } label: {
                        if saving { ProgressView().scaleEffect(0.7) } else { Image(systemName: "square.and.arrow.down") }
                    }
                    .disabled(saving)
                }
            }
            .sheet(isPresented: $showShare) {
                if let shareURL = URL(string: url) { ShareSheet(items: [shareURL]) }
            }
        }
    }
}
