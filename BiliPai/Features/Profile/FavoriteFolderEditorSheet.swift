import SwiftUI

/// 新建/编辑收藏夹弹窗（对齐上游 createFavFolder / editFavFolder）
struct FavoriteFolderEditorSheet: View {
    let api: BiliAPI
    let folder: FavoriteFolder?
    let onSaved: () -> Void
    @State private var title: String
    @State private var intro: String
    @State private var isPrivate: Bool
    @State private var saving = false
    @State private var errorMessage: String?
    @Environment(\.dismiss) private var dismiss

    init(api: BiliAPI, folder: FavoriteFolder?, onSaved: @escaping () -> Void) {
        self.api = api
        self.folder = folder
        self.onSaved = onSaved
        _title = State(initialValue: folder?.title ?? "")
        _intro = State(initialValue: folder?.intro ?? "")
        _isPrivate = State(initialValue: (folder?.attr?.value ?? 0) == 1)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("收藏夹信息") {
                    TextField("标题", text: $title)
                    TextField("简介（可选）", text: $intro)
                    Toggle("私密收藏夹", isOn: $isPrivate)
                }
                if let errorMessage {
                    Section {
                        Text(errorMessage).font(.caption).foregroundStyle(.orange)
                    }
                }
            }
            .navigationTitle(folder == nil ? "新建收藏夹" : "编辑收藏夹")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("取消") { dismiss() } }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { save() } label: {
                        if saving { ProgressView() } else { Text("保存").bold() }
                    }
                    .disabled(saving)
                }
            }
        }
    }

    private func save() {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTitle.isEmpty else { errorMessage = "请输入收藏夹标题"; return }
        let trimmedIntro = intro.trimmingCharacters(in: .whitespacesAndNewlines)
        let privacy = isPrivate ? 1 : 0
        saving = true
        errorMessage = nil
        Task {
            do {
                if let folder, let fid = folder.fid?.value {
                    _ = try await api.editFavoriteFolder(mediaID: fid, title: trimmedTitle, intro: trimmedIntro, privacy: privacy)
                } else {
                    _ = try await api.createFavoriteFolder(title: trimmedTitle, intro: trimmedIntro, privacy: privacy)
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
