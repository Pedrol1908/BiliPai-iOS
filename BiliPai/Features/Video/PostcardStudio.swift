import SwiftUI
import AVFoundation
import UIKit
import CoreImage

enum PostcardTemplate: String, CaseIterable, Identifiable {
    case cinema = "电影胶片"
    case polaroid = "相纸明信片"
    case atmosphere = "流光卡片"
    var id: String { rawValue }
}

@MainActor
final class PostcardStudioModel: ObservableObject {
    @Published var template: PostcardTemplate = .cinema
    @Published var quote: String
    @Published var moodNote = ""
    @Published var showMetadata = true
    @Published private(set) var rendering = false
    @Published private(set) var renderedImage: UIImage?
    @Published private(set) var errorMessage: String?
    let nearby: [String]
    let videoURL: String?
    let coverURL: String?
    let title: String
    let upName: String
    let position: TimeInterval
    let bvid: String
    let qrImage: UIImage?

    init(videoURL: String?, coverURL: String?, title: String, upName: String, position: TimeInterval, nearby: [String], bvid: String) {
        self.videoURL = videoURL
        self.coverURL = coverURL
        self.title = title.isEmpty ? "视频明信片" : title
        self.upName = upName
        self.position = position
        self.nearby = nearby
        self.bvid = bvid
        self.quote = nearby.first ?? ""
        self.qrImage = bvid.isEmpty ? nil : PostcardStudioModel.makeQR("https://www.bilibili.com/video/\(bvid)")
    }

    var timestampText: String {
        let total = max(0, Int(position))
        if total >= 3600 { return String(format: "%d:%02d:%02d", total / 3600, (total % 3600) / 60, total % 60) }
        return String(format: "%02d:%02d", total / 60, total % 60)
    }

    func render() async {
        guard !rendering else { return }
        rendering = true
        errorMessage = nil
        let background = await loadBackground()
        let card = PostcardCardView(
            template: template, quote: quote, moodNote: moodNote, showMetadata: showMetadata,
            background: background, title: title, upName: upName, timestamp: timestampText, qrImage: qrImage
        )
        let renderer = ImageRenderer(content: card.frame(width: 1080, height: 1440))
        renderer.scale = 1
        if let image = renderer.uiImage {
            renderedImage = image
        } else {
            errorMessage = "明信片生成失败"
        }
        rendering = false
    }

    private func loadBackground() async -> UIImage? {
        if let videoURL, let url = URL(string: videoURL) {
            let asset = AVURLAsset(url: url)
            let generator = AVAssetImageGenerator(asset: asset)
            generator.appliesPreferredTrackTransform = true
            generator.maximumSize = CGSize(width: 1080, height: 1440)
            let time = CMTime(seconds: max(0, position), preferredTimescale: 600)
            if let result = try? await generator.image(at: time) {
                return UIImage(cgImage: result.image)
            }
        }
        if let coverURL, let url = URL(string: coverURL) {
            if let result = try? await URLSession.shared.data(from: url), let image = UIImage(data: result.0) {
                return image
            }
        }
        return nil
    }

    private static func makeQR(_ text: String) -> UIImage? {
        guard let filter = CIFilter(name: "CIQRCodeGenerator") else { return nil }
        filter.setValue(Data(text.utf8), forKey: "inputMessage")
        filter.setValue("M", forKey: "inputCorrectionLevel")
        guard let output = filter.outputImage else { return nil }
        let scaled = output.transformed(by: CGAffineTransform(scaleX: 8, y: 8))
        let context = CIContext()
        guard let cg = context.createCGImage(scaled, from: scaled.extent) else { return nil }
        return UIImage(cgImage: cg)
    }
}

/// 视频台词明信片（适配上游 VideoPostcardTemplate / VideoPostcardDraft / VideoPostcardRenderConfig）
struct PostcardCardView: View {
    let template: PostcardTemplate
    let quote: String
    let moodNote: String
    let showMetadata: Bool
    let background: UIImage?
    let title: String
    let upName: String
    let timestamp: String
    let qrImage: UIImage?

    var body: some View {
        ZStack {
            backgroundLayer
            switch template {
            case .cinema: cinemaOverlay
            case .polaroid: polaroidOverlay
            case .atmosphere: atmosphereOverlay
            }
        }
        .frame(width: 1080, height: 1440)
        .clipped()
    }

    @ViewBuilder
    private var backgroundLayer: some View {
        if let background {
            Image(uiImage: background).resizable().scaledToFill().frame(width: 1080, height: 1440).clipped()
        } else {
            LinearGradient(colors: [BiliPalette.rose.opacity(0.85), BiliPalette.violet.opacity(0.9)], startPoint: .topLeading, endPoint: .bottomTrailing)
        }
    }

    private var cinemaOverlay: some View {
        ZStack(alignment: .bottomLeading) {
            LinearGradient(colors: [.clear, .black.opacity(0.88)], startPoint: .center, endPoint: .bottom)
            VStack(alignment: .leading, spacing: 24) {
                Spacer()
                Text("“\(quote.isEmpty ? "记录这一刻" : quote)”")
                    .font(.system(size: 54, weight: .bold))
                    .foregroundStyle(.white)
                    .lineLimit(6)
                    .multilineTextAlignment(.leading)
                if !moodNote.isEmpty {
                    Text(moodNote).font(.system(size: 34)).foregroundStyle(.white.opacity(0.85))
                }
                metadataRow(foreground: .white)
            }
            .padding(56)
        }
    }

    private var polaroidOverlay: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 0)
            VStack(alignment: .leading, spacing: 18) {
                Text("“\(quote.isEmpty ? "记录这一刻" : quote)”")
                    .font(.system(size: 46, weight: .semibold))
                    .foregroundStyle(.black.opacity(0.86))
                    .lineLimit(5)
                if !moodNote.isEmpty {
                    Text(moodNote).font(.system(size: 30)).foregroundStyle(.black.opacity(0.6))
                }
                metadataRow(foreground: .black.opacity(0.65))
            }
            .padding(44)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.white)
        }
        .padding(.top, 560)
    }

    private var atmosphereOverlay: some View {
        ZStack(alignment: .bottomLeading) {
            LinearGradient(colors: [BiliPalette.violet.opacity(0.55), .black.opacity(0.55)], startPoint: .top, endPoint: .bottom)
            VStack(alignment: .leading, spacing: 22) {
                Spacer()
                Text("“\(quote.isEmpty ? "记录这一刻" : quote)”")
                    .font(.system(size: 56, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
                    .lineLimit(6)
                if !moodNote.isEmpty {
                    Text(moodNote).font(.system(size: 34)).foregroundStyle(.white.opacity(0.88))
                }
                metadataRow(foreground: .white)
            }
            .padding(56)
        }
    }

    @ViewBuilder
    private func metadataRow(foreground: Color) -> some View {
        if showMetadata {
            HStack(alignment: .center, spacing: 24) {
                VStack(alignment: .leading, spacing: 10) {
                    Text(title).font(.system(size: 36, weight: .bold)).foregroundStyle(foreground).lineLimit(2)
                    if !upName.isEmpty {
                        Text("UP主：\(upName)").font(.system(size: 28)).foregroundStyle(foreground.opacity(0.8))
                    }
                    Text("时间戳 \(timestamp)").font(.system(size: 26).monospacedDigit()).foregroundStyle(foreground.opacity(0.7))
                }
                Spacer(minLength: 0)
                if let qrImage {
                    Image(uiImage: qrImage).interpolation(.none).resizable().frame(width: 120, height: 120).clipShape(RoundedRectangle(cornerRadius: 8))
                }
            }
        }
    }
}

struct PostcardStudioSheet: View {
    let videoURL: String?
    let coverURL: String?
    let title: String
    let upName: String
    let position: TimeInterval
    let nearby: [String]
    let bvid: String
    @StateObject private var model: PostcardStudioModel
    @State private var showShare = false
    @State private var saveStatus: String?
    @Environment(\.dismiss) private var dismiss

    init(videoURL: String?, coverURL: String?, title: String, upName: String, position: TimeInterval, nearby: [String], bvid: String) {
        self.videoURL = videoURL
        self.coverURL = coverURL
        self.title = title
        self.upName = upName
        self.position = position
        self.nearby = nearby
        self.bvid = bvid
        _model = StateObject(wrappedValue: PostcardStudioModel(videoURL: videoURL, coverURL: coverURL, title: title, upName: upName, position: position, nearby: nearby, bvid: bvid))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if let image = model.renderedImage {
                        Image(uiImage: image).resizable().scaledToFit().frame(maxHeight: 360).clipShape(RoundedRectangle(cornerRadius: 16))
                    } else {
                        PostcardCardView(
                            template: model.template, quote: model.quote, moodNote: model.moodNote, showMetadata: model.showMetadata,
                            background: nil, title: model.title, upName: model.upName, timestamp: model.timestampText, qrImage: model.qrImage
                        )
                        .aspectRatio(3 / 4, contentMode: .fit)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .frame(maxHeight: 360)
                    }
                    Picker("模板", selection: $model.template) {
                        ForEach(PostcardTemplate.allCases) { item in Text(item.rawValue).tag(item) }
                    }
                    .pickerStyle(.segmented)
                    VStack(alignment: .leading, spacing: 6) {
                        Text("台词 / 引言").font(.caption).foregroundStyle(.secondary)
                        TextField("输入台词或选择下方弹幕", text: $model.quote, axis: .vertical).lineLimit(2...4).textFieldStyle(.roundedBorder)
                    }
                    if !model.nearby.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(model.nearby, id: \.self) { text in
                                    Button { model.quote = text } label: {
                                        Text(text).font(.caption2).lineLimit(1).padding(.horizontal, 10).padding(.vertical, 6).glassSurface(radius: 10)
                                    }.buttonStyle(.plain)
                                }
                            }
                        }
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        Text("心情短注（可选）").font(.caption).foregroundStyle(.secondary)
                        TextField("写一句当下的心情…", text: $model.moodNote).textFieldStyle(.roundedBorder)
                    }
                    Toggle("显示视频信息与二维码", isOn: $model.showMetadata)
                    if let error = model.errorMessage { Text(error).font(.caption).foregroundStyle(.orange) }
                    Button { Task { await model.render() } } label: {
                        HStack {
                            if model.rendering { ProgressView().tint(.white) }
                            Text(model.rendering ? "生成中…" : "生成明信片").font(.subheadline.weight(.semibold))
                        }.frame(maxWidth: .infinity).padding(.vertical, 8)
                    }
                    .buttonStyle(.borderedProminent).tint(BiliPalette.rose).disabled(model.rendering)
                    if model.renderedImage != nil {
                        Button { showShare = true } label: {
                            Label("分享明信片", systemImage: "square.and.arrow.up").frame(maxWidth: .infinity).padding(.vertical, 6)
                        }.buttonStyle(.bordered).tint(BiliPalette.sky)
                        Button {
                            guard let image = model.renderedImage else { return }
                            Task {
                                do {
                                    try await ImageSaveHelper.saveImage(image)
                                    saveStatus = "明信片已保存到相册"
                                } catch { saveStatus = error.localizedDescription }
                            }
                        } label: {
                            Label("保存到相册", systemImage: "square.and.arrow.down").frame(maxWidth: .infinity).padding(.vertical, 6)
                        }.buttonStyle(.bordered).tint(BiliPalette.rose)
                        if let saveStatus { Text(saveStatus).font(.caption).foregroundStyle(.secondary) }
                    }
                }
                .padding(16)
            }
            .navigationTitle("台词明信片")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("完成") { dismiss() } } }
            .sheet(isPresented: $showShare) {
                if let image = model.renderedImage { ShareSheet(items: [image]) }
            }
        }
    }
}
