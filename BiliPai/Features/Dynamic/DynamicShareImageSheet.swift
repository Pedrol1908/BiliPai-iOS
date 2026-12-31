import SwiftUI
import UIKit
import Foundation

/// 动态分享卡片（文字 + 可选首图，ImageRenderer 输出）
struct DynamicShareCard: View {
    let entry: DynamicEntry
    let image: UIImage?

    private var parsed: (text: String, images: [String]) { DynamicModel.parseCard(entry.card) }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.96, green: 0.84, blue: 0.92), Color(red: 0.78, green: 0.87, blue: 0.99)],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 8) {
                    Circle().fill(.white.opacity(0.3)).frame(width: 32, height: 32)
                        .overlay(Text(String((entry.displayUser?.uname ?? "用").prefix(1))).font(.caption.weight(.bold)).foregroundStyle(.white))
                    VStack(alignment: .leading, spacing: 1) {
                        Text(entry.displayUser?.uname ?? "哔哩用户").font(.caption.weight(.semibold)).foregroundStyle(.white)
                        if let ts = entry.displayTimestamp?.value {
                            Text(Self.relativeTime(ts)).font(.caption2).foregroundStyle(.white.opacity(0.8))
                        }
                    }
                    Spacer()
                    Text("BiliPai 动态").font(.caption2.weight(.semibold)).foregroundStyle(.white.opacity(0.85))
                }
                if let image {
                    Image(uiImage: image).resizable().scaledToFill()
                        .frame(maxWidth: .infinity)
                        .frame(height: 132)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                Text(parsed.text.isEmpty ? "分享一条动态" : parsed.text)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.white)
                    .lineLimit(image == nil ? 8 : 4)
                    .minimumScaleFactor(0.75)
                Spacer(minLength: 0)
            }
            .padding(22)
        }
        .frame(width: 360, height: 360)
        .clipShape(RoundedRectangle(cornerRadius: 28))
    }

    private static func relativeTime(_ ts: Int) -> String {
        let date = Date(timeIntervalSince1970: TimeInterval(ts))
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm"
        return formatter.string(from: date)
    }
}

/// 动态分享图预览/分享/保存弹窗
struct DynamicShareImageSheet: View {
    let entry: DynamicEntry
    @State private var coverImage: UIImage?
    @State private var rendered: UIImage?
    @State private var status: String?
    @State private var showShare = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                if let rendered {
                    Image(uiImage: rendered).resizable().scaledToFit()
                        .frame(maxHeight: 380)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                } else {
                    ProgressView().tint(BiliPalette.rose).frame(height: 360)
                }
                HStack(spacing: 12) {
                    Button { showShare = true } label: {
                        Label("分享图片", systemImage: "square.and.arrow.up")
                    }
                    .buttonStyle(.borderedProminent).tint(BiliPalette.rose)
                    .disabled(rendered == nil)
                    Button {
                        guard let rendered else { return }
                        Task {
                            do {
                                try await ImageSaveHelper.saveImage(rendered)
                                status = "已保存到相册"
                            } catch { status = error.localizedDescription }
                        }
                    } label: {
                        Label("保存到相册", systemImage: "square.and.arrow.down")
                    }
                    .buttonStyle(.bordered)
                    .disabled(rendered == nil)
                }
                if let status { Text(status).font(.caption).foregroundStyle(.secondary) }
                Spacer()
            }
            .padding(16)
            .navigationTitle("动态分享图")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("完成") { dismiss() } } }
            .task { await loadAndRender() }
            .sheet(isPresented: $showShare) {
                if let rendered { ShareSheet(items: [rendered]) }
            }
        }
    }

    private func loadAndRender() async {
        if rendered != nil { return }
        if let first = DynamicModel.parseCard(entry.card).images.first,
           let url = URL(string: first),
           let result = try? await URLSession.shared.data(from: url),
           let image = UIImage(data: result.0) {
            coverImage = image
        }
        let renderer = ImageRenderer(content: DynamicShareCard(entry: entry, image: coverImage))
        renderer.scale = 3
        renderer.proposedSize = ProposedViewSize(width: 360, height: 360)
        rendered = renderer.uiImage
    }
}
