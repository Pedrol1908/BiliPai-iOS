import SwiftUI
import PhotosUI
import UIKit

/// 发布动态弹窗（对齐上游 DynamicCreateRepository.publish：支持纯文本与最多 9 张图片动态）
struct DynamicComposerSheet: View {
    let api: BiliAPI
    let vault: CredentialVault
    let editingID: String?
    let initialText: String
    let onPosted: () -> Void
    private static let draftKey = "bilipai.dynamic.draft"
    @State private var content = ""
    @State private var posting = false
    @State private var errorMessage: String?
    @State private var selectedItems: [PhotosPickerItem] = []
    @State private var selectedImages: [UIImage] = []
    @State private var loadingImages = false
    @State private var showMentionPicker = false
    @Environment(\.dismiss) private var dismiss

    init(api: BiliAPI, vault: CredentialVault, editingID: String? = nil, initialText: String = "", onPosted: @escaping () -> Void) {
        self.api = api
        self.vault = vault
        self.editingID = editingID
        self.initialText = initialText
        self.onPosted = onPosted
        let savedDraft = editingID == nil && initialText.isEmpty ? (UserDefaults.standard.string(forKey: Self.draftKey) ?? "") : ""
        _content = State(initialValue: initialText.isEmpty ? savedDraft : initialText)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("发布动态") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(["😂", "👍", "❤️", "🎉", "666", "支持", "好耶"], id: \.self) { emoji in
                                Button {
                                    content += emoji
                                } label: {
                                    Text(emoji).font(.callout)
                                        .padding(.horizontal, 8).padding(.vertical, 4)
                                        .background(.ultraThinMaterial, in: Capsule())
                                }
                                .buttonStyle(.plain)
                            }
                            Button {
                                showMentionPicker = true
                            } label: {
                                Image(systemName: "at").font(.callout)
                                    .padding(.horizontal, 8).padding(.vertical, 4)
                                    .background(.ultraThinMaterial, in: Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    TextEditor(text: $content)
                        .frame(minHeight: 140)
                        .font(.subheadline)
                    HStack {
                        Spacer()
                        Text("\(content.count)/1000").font(.caption2).foregroundStyle(content.count > 1000 ? Color.orange : Color.secondary)
                    }
                    if editingID == nil {
                        Text("草稿会自动保存在本机，发布成功后自动清除。").font(.caption2).foregroundStyle(.secondary)
                        if !content.isEmpty {
                            Button("丢弃草稿", role: .destructive) {
                                content = ""
                                UserDefaults.standard.removeObject(forKey: Self.draftKey)
                            }
                            .font(.caption)
                        }
                    }
                }
                if editingID == nil {
                    Section("图片（最多 9 张）") {
                        if !selectedImages.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(Array(selectedImages.enumerated()), id: \.offset) { idx, image in
                                    ZStack(alignment: .topTrailing) {
                                        Image(uiImage: image)
                                            .resizable().scaledToFill()
                                            .frame(width: 72, height: 72)
                                            .clipShape(RoundedRectangle(cornerRadius: 8))
                                        Button {
                                            guard selectedImages.indices.contains(idx) else { return }
                                            selectedImages.remove(at: idx)
                                        } label: {
                                            Image(systemName: "xmark.circle.fill")
                                                .font(.caption)
                                                .foregroundStyle(.white, .black.opacity(0.6))
                                        }
                                        .buttonStyle(.plain)
                                        .padding(2)
                                    }
                                }
                            }
                        }
                    }
                        PhotosPicker(selection: $selectedItems, maxSelectionCount: 9, matching: .images) {
                            Label("选择图片", systemImage: "photo.on.rectangle")
                        }
                        if loadingImages {
                            HStack(spacing: 6) {
                                ProgressView().scaleEffect(0.8)
                                Text("正在读取图片…").font(.caption2).foregroundStyle(.secondary)
                            }
                        }
                    }
                } else {
                    Section {
                        Text("编辑动态当前支持修改文字内容").font(.caption2).foregroundStyle(.secondary)
                    }
                }
                if let errorMessage {
                    Section {
                        Text(errorMessage).font(.caption).foregroundStyle(.orange)
                    }
                }
            }
            .navigationTitle(editingID == nil ? "发动态" : "编辑动态")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("取消") { dismiss() } }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { post() } label: {
                        if posting { ProgressView() } else { Text("发布").bold() }
                    }
                    .disabled(posting || loadingImages || content.count > 1000 || (content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && selectedImages.isEmpty))
                }
            }
            .onChange(of: selectedItems) { _, items in
                guard !items.isEmpty else { return }
                Task { await loadSelectedImages(items) }
            }
            .sheet(isPresented: $showMentionPicker) {
                MentionPickerSheet(api: api) { name in
                    content += "@\(name) "
                }
            }
            .onChange(of: content) { _, newValue in
                if editingID == nil {
                    if newValue.isEmpty { UserDefaults.standard.removeObject(forKey: Self.draftKey) }
                    else { UserDefaults.standard.set(newValue, forKey: Self.draftKey) }
                }
            }
        }
    }

    private func loadSelectedImages(_ items: [PhotosPickerItem]) async {
        loadingImages = true
        let remaining = max(0, 9 - selectedImages.count)
        var loaded: [UIImage] = []
        for item in items.prefix(remaining) {
            if let data = try? await item.loadTransferable(type: Data.self), let image = UIImage(data: data) {
                loaded.append(Self.resizedImage(image, maxDimension: 1600))
            }
        }
        selectedImages.append(contentsOf: loaded)
        selectedItems = []
        loadingImages = false
    }

    private static func resizedImage(_ image: UIImage, maxDimension: CGFloat) -> UIImage {
        let size = image.size
        let maxSide = max(size.width, size.height)
        guard maxSide > maxDimension, maxSide > 0 else { return image }
        let scale = maxDimension / maxSide
        let newSize = CGSize(width: max(1, size.width * scale), height: max(1, size.height * scale))
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: newSize, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: newSize))
        }
    }

    private func post() {
        let trimmed = content.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty || !selectedImages.isEmpty else { errorMessage = "请输入动态内容或选择图片"; return }
        guard content.count <= 1000 else { errorMessage = "动态内容不能超过 1000 字"; return }
        let imagesToUpload = selectedImages
        posting = true
        errorMessage = nil
        Task {
            do {
                if let editingID {
                    _ = try await api.editDynamic(dynamicID: editingID, content: trimmed)
                } else if imagesToUpload.isEmpty {
                    _ = try await api.createDynamic(content: trimmed)
                } else {
                    var uploaded: [DynamicUploadImageData] = []
                    for (idx, image) in imagesToUpload.enumerated() {
                        guard let data = image.jpegData(compressionQuality: 0.85) else {
                            throw BiliError.decoding("图片编码失败")
                        }
                        let item = try await api.uploadDynamicImage(data: data, fileName: "dynamic_\(idx).jpg", mimeType: "image/jpeg")
                        uploaded.append(item)
                    }
                    _ = try await api.createDynamicWithImages(content: trimmed, images: uploaded)
                }
                if editingID == nil { UserDefaults.standard.removeObject(forKey: Self.draftKey) }
                posting = false
                onPosted()
                dismiss()
            } catch {
                posting = false
                errorMessage = error.localizedDescription
            }
        }
    }
}
