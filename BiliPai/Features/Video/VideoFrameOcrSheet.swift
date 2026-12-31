import SwiftUI
import AVFoundation
import UIKit
import Vision

struct OcrTextBlock: Identifiable, Hashable {
    let id: Int
    let text: String
}

@MainActor
final class VideoFrameOcrModel: ObservableObject {
    @Published private(set) var frame: UIImage?
    @Published private(set) var blocks: [OcrTextBlock] = []
    @Published var selected: Set<Int> = []
    @Published private(set) var loading = false
    @Published private(set) var errorMessage: String?
    private let videoURL: String?
    private let coverURL: String?
    let position: TimeInterval

    init(videoURL: String?, coverURL: String?, position: TimeInterval) {
        self.videoURL = videoURL
        self.coverURL = coverURL
        self.position = position
    }

    var timestampText: String {
        let total = max(0, Int(position))
        if total >= 3600 { return String(format: "%d:%02d:%02d", total / 3600, (total % 3600) / 60, total % 60) }
        return String(format: "%02d:%02d", total / 60, total % 60)
    }

    var selectedText: String {
        blocks.filter { selected.contains($0.id) }.map { $0.text }.joined(separator: "\n\n")
    }

    var allSelected: Bool { !blocks.isEmpty && selected.count == blocks.count }

    func toggle(_ block: OcrTextBlock) {
        if selected.contains(block.id) { selected.remove(block.id) } else { selected.insert(block.id) }
    }

    func toggleAll() {
        if allSelected { selected.removeAll() } else { selected = Set(blocks.map { $0.id }) }
    }

    func recognize() async {
        guard !loading else { return }
        loading = true
        errorMessage = nil
        blocks = []
        selected = []
        let image = await loadFrame()
        frame = image
        guard let image, let cgImage = image.cgImage else {
            loading = false
            errorMessage = "无法获取当前画面，请稍后重试"
            return
        }
        let texts = Self.recognizeText(cgImage: cgImage)
        let normalized = Self.normalize(texts)
        if normalized.isEmpty {
            errorMessage = "未能识别当前画面文字，请换一帧重试"
        } else {
            blocks = normalized
            selected = Set(normalized.map { $0.id })
        }
        loading = false
    }

    private func loadFrame() async -> UIImage? {
        if let videoURL, let url = URL(string: videoURL) {
            let asset = AVURLAsset(url: url)
            let generator = AVAssetImageGenerator(asset: asset)
            generator.appliesPreferredTrackTransform = true
            generator.maximumSize = CGSize(width: 1280, height: 1280)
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

    /// 规范化 OCR 文本块（对齐上游 normalizeOcrBlocks：逐行 trim、去空行）
    static func normalize(_ raw: [String]) -> [OcrTextBlock] {
        var nextId = 0
        var result: [OcrTextBlock] = []
        for item in raw {
            let cleaned = item.replacingOccurrences(of: "\r\n", with: "\n")
                .components(separatedBy: "\n")
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty }
                .joined(separator: "\n")
            if !cleaned.isEmpty {
                result.append(OcrTextBlock(id: nextId, text: cleaned))
                nextId += 1
            }
        }
        return result
    }

    /// 端侧文字识别（iOS Vision 等效 Android ML Kit OCR），按从上到下、从左到右排序
    nonisolated static func recognizeText(cgImage: CGImage) -> [String] {
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true
        request.recognitionLanguages = ["zh-Hans", "en-US"]
        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        do {
            try handler.perform([request])
        } catch {
            return []
        }
        let observations = request.results ?? []
        let sorted = observations.sorted { lhs, rhs in
            let dy = lhs.boundingBox.maxY - rhs.boundingBox.maxY
            if abs(dy) > 0.02 { return dy > 0 }
            return lhs.boundingBox.minX < rhs.boundingBox.minX
        }
        return sorted.compactMap { $0.topCandidates(1).first?.string }
    }
}

/// 视频画面文字识别（适配上游 VideoFrameOcrSheet / OnDeviceFrameOcrEngine / VideoFrameOcrPolicy）
struct VideoFrameOcrSheet: View {
    let videoURL: String?
    let coverURL: String?
    let position: TimeInterval
    @StateObject private var model: VideoFrameOcrModel
    @State private var showShare = false
    @Environment(\.dismiss) private var dismiss

    init(videoURL: String?, coverURL: String?, position: TimeInterval) {
        self.videoURL = videoURL
        self.coverURL = coverURL
        self.position = position
        _model = StateObject(wrappedValue: VideoFrameOcrModel(videoURL: videoURL, coverURL: coverURL, position: position))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    header
                    if let frame = model.frame {
                        Image(uiImage: frame).resizable().scaledToFit().frame(maxHeight: 200).clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    if model.loading {
                        ProgressView().tint(BiliPalette.rose).padding(.top, 30).frame(maxWidth: .infinity)
                    } else if let error = model.errorMessage {
                        VStack(spacing: 10) {
                            Text(error).font(.footnote).foregroundStyle(.secondary)
                            Button("重试") { Task { await model.recognize() } }.font(.caption.weight(.semibold))
                        }
                        .frame(maxWidth: .infinity).padding(.vertical, 24)
                    } else if !model.blocks.isEmpty {
                        HStack {
                            Text("识别到 \(model.blocks.count) 段文字").font(.caption).foregroundStyle(.secondary)
                            Spacer()
                            Button(model.allSelected ? "取消全选" : "全选") { model.toggleAll() }.font(.caption.weight(.semibold))
                        }
                        ForEach(model.blocks) { block in
                            Button { model.toggle(block) } label: { blockRow(block) }.buttonStyle(.plain)
                        }
                        actionBar
                    }
                }
                .padding(16)
            }
            .navigationTitle("画面文字识别")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("完成") { dismiss() } } }
            .task { if model.blocks.isEmpty && !model.loading { await model.recognize() } }
            .sheet(isPresented: $showShare) { ShareSheet(items: [model.selectedText]) }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("识别当前画面中的文字").font(.subheadline.weight(.semibold))
            Text("画面时间 \(model.timestampText)").font(.caption).foregroundStyle(.secondary)
        }
    }

    private func blockRow(_ block: OcrTextBlock) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: model.selected.contains(block.id) ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(model.selected.contains(block.id) ? BiliPalette.rose : .secondary)
            Text(block.text).font(.footnote).multilineTextAlignment(.leading).frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(10)
        .glassSurface(radius: 12)
    }

    private var actionBar: some View {
        HStack(spacing: 10) {
            Button {
                UIPasteboard.general.string = model.selectedText
            } label: {
                Label("复制所选", systemImage: "doc.on.doc").frame(maxWidth: .infinity).padding(.vertical, 6)
            }
            .buttonStyle(.bordered)
            .disabled(model.selected.isEmpty)
            Button {
                showShare = true
            } label: {
                Label("分享所选", systemImage: "square.and.arrow.up").frame(maxWidth: .infinity).padding(.vertical, 6)
            }
            .buttonStyle(.bordered)
            .disabled(model.selected.isEmpty)
        }
        .tint(BiliPalette.rose)
    }
}
