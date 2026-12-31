import SwiftUI

@MainActor
final class ProfileModel: ObservableObject {
    @Published private(set) var history: [HistoryEntry] = []
    @Published private(set) var folders: [FavoriteFolder] = []
    @Published private(set) var collectedFolders: [FavoriteFolder] = []
    @Published var historyKeyword = ""
    @Published private(set) var searchingHistory = false
    @Published private(set) var loading = false
    @Published var folderError: String?
    private let api: BiliAPI
    private let vault: CredentialVault
    init(api: BiliAPI, vault: CredentialVault) {
        self.api = api
        self.vault = vault
    }
    func load() async {
        guard vault.isLoggedIn else { return }
        loading = true
        history = (try? await api.history()) ?? []
        if let mid = vault.profile?.mid {
            folders = (try? await api.favorites(uid: mid)) ?? []
            collectedFolders = (try? await api.collectedFavoriteFolders(uid: mid)) ?? []
        }
        loading = false
    }

    /// 删除收藏夹（上游 deleteFavFolders）
    func deleteFolder(_ folder: FavoriteFolder) async {
        guard let fid = folder.fid?.value else { return }
        folderError = nil
        do {
            _ = try await api.deleteFavoriteFolders(mediaIDs: [fid])
            folders.removeAll { $0.id == folder.id }
        } catch {
            folderError = error.localizedDescription
        }
    }

    /// 取消收藏他人收藏夹（上游 unfavoriteFolder）
    func unfavoriteFolder(_ folder: FavoriteFolder) async {
        guard let fid = folder.fid?.value else { return }
        folderError = nil
        do {
            _ = try await api.unfavoriteFolder(mediaID: fid)
            collectedFolders.removeAll { $0.id == folder.id }
        } catch {
            folderError = error.localizedDescription
        }
    }

    func removeHistory(_ entry: HistoryEntry) async {
        guard let kid = entry.historyKid else { return }
        do {
            _ = try await api.deleteHistory(kid: kid)
            history.removeAll { $0.id == entry.id }
        } catch { }
    }

    /// 批量删除观看历史，返回成功移除数量
    func removeManyHistory(_ targets: [HistoryEntry]) async -> Int {
        var removed = Set<String>()
        for entry in targets {
            guard let kid = entry.historyKid else { continue }
            do {
                _ = try await api.deleteHistory(kid: kid)
                removed.insert(entry.id)
            } catch { }
        }
        if !removed.isEmpty { history.removeAll { removed.contains($0.id) } }
        return removed.count
    }

    func clearHistory() async {
        do {
            _ = try await api.clearHistory()
            history.removeAll()
        } catch { }
    }

    /// 搜索观看历史（上游 searchHistory）
    func searchHistory() async {
        let keyword = historyKeyword.trimmingCharacters(in: .whitespacesAndNewlines)
        guard vault.isLoggedIn else { return }
        guard !keyword.isEmpty else { await load(); return }
        searchingHistory = true
        do { history = try await api.searchHistory(keyword: keyword) } catch { }
        searchingHistory = false
    }
}