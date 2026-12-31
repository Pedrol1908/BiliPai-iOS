import SwiftUI
import UIKit

@MainActor
final class LiveEmoticonModel: ObservableObject {
    @Published private(set) var packages: [EmoticonPkg] = []
    @Published private(set) var loading = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var copiedHint: String?
    private let api: BiliAPI
    private let roomID: Int

    init(api: BiliAPI, roomID: Int) {
        self.api = api
        self.roomID = roomID
    }

    var nonEmptyPackages: [EmoticonPkg] {
        packages.filter { !($0.emoticons ?? []).isEmpty }
    }

    func load() async {
        guard !loading else { return }
        guard roomID > 0 else { errorMessage = "缺少直播间信息"; return }
        loading = true
        errorMessage = nil
        do {
            packages = try await api.liveEmoticons(roomID: roomID)
        } catch {
            errorMessage = error.localizedDescription
        }
        loading = false
    }

    func copyEmoji(_ emoticon: LiveDanmakuEmoticon) {
        let text = (emoticon.emoji?.isEmpty == false) ? (emoticon.emoji ?? "") : (emoticon.des ?? "")
        guard !text.isEmpty else { return }
        UIPasteboard.general.string = text
        copiedHint = "已复制「\(text)」"
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 1_200_000_000)
            if copiedHint == "已复制「\(text)」" { copiedHint = nil }
        }
    }
}

/// 直播间表情包（适配上游 LiveEmoticonModels / getLiveEmoticons）
struct LiveEmoticonSheet: View {
    let roomID: Int
    let api: BiliAPI
    let onPick: ((LiveDanmakuEmoticon, Int) -> Void)?
    @StateObject private var model: LiveEmoticonModel
    @Environment(\.dismiss) private var dismiss

    init(roomID: Int, api: BiliAPI, onPick: ((LiveDanmakuEmoticon, Int) -> Void)? = nil) {
        self.roomID = roomID
        self.api = api
        self.onPick = onPick
        _model = StateObject(wrappedValue: LiveEmoticonModel(api: api, roomID: roomID))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if let hint = model.copiedHint {
                        Text(hint).font(.caption.weight(.semibold)).foregroundStyle(BiliPalette.rose)
                    }
                    if model.loading && model.packages.isEmpty {
                        ProgressView().tint(BiliPalette.rose).padding(.top, 60).frame(maxWidth: .infinity)
                    } else if let error = model.errorMessage, model.packages.isEmpty {
                        FeedStateView(message: error) { Task { await model.load() } }
                    } else if model.nonEmptyPackages.isEmpty {
                        FeedStateView(message: "该直播间暂无表情包", retry: nil)
                    } else {
                        ForEach(model.nonEmptyPackages) { pkg in
                            packageSection(pkg)
                        }
                    }
                }
                .padding(16)
            }
            .navigationTitle("直播间表情")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("完成") { dismiss() } } }
            .task { if model.packages.isEmpty && !model.loading { await model.load() } }
        }
    }

    private func packageSection(_ pkg: EmoticonPkg) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            if let name = pkg.pkgName, !name.isEmpty {
                Text(name).font(.subheadline.weight(.bold))
            }
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 74), spacing: 10)], spacing: 12) {
                ForEach(pkg.emoticons ?? []) { emoticon in
                    Button { pick(emoticon, pkgType: pkg.pkgType?.value ?? 0) } label: { emoticonCell(emoticon) }
                        .buttonStyle(.plain)
                }
            }
        }
    }

    private func pick(_ emoticon: LiveDanmakuEmoticon, pkgType: Int) {
        guard let onPick else {
            model.copyEmoji(emoticon)
            return
        }
        if pkgType == 3 {
            let text = (emoticon.emoji?.isEmpty == false) ? (emoticon.emoji ?? "") : (emoticon.des ?? "")
            if text.isEmpty {
                model.copyEmoji(emoticon)
            } else {
                onPick(emoticon, pkgType)
                dismiss()
            }
        } else {
            let unique = emoticon.emoticonUnique?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            if unique.isEmpty {
                model.copyEmoji(emoticon)
            } else {
                onPick(emoticon, pkgType)
                dismiss()
            }
        }
    }

    private func emoticonCell(_ emoticon: LiveDanmakuEmoticon) -> some View {
        VStack(spacing: 4) {
            if let url = emoticon.url, !url.isEmpty {
                AsyncImage(url: URL(string: url)) { phase in
                    if case .success(let img) = phase { img.resizable().scaledToFit() }
                    else { Text(emoticon.emoji ?? "🙂").font(.title2) }
                }
                .frame(width: 56, height: 56)
            } else {
                Text(emoticon.emoji ?? "🙂").font(.title2).frame(width: 56, height: 56)
            }
            Text(emoticon.des ?? emoticon.emoji ?? "").font(.caption2).foregroundStyle(.secondary).lineLimit(1)
        }
        .padding(6)
        .frame(maxWidth: .infinity)
        .glassSurface(radius: 12)
    }
}
