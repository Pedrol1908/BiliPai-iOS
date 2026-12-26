import SwiftUI

@MainActor
final class ProfileModel: ObservableObject {
    @Published private(set) var history: [HistoryEntry] = []
    @Published private(set) var folders: [FavoriteFolder] = []
    @Published private(set) var loading = false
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
        }
        loading = false
    }

    func removeHistory(_ entry: HistoryEntry) async {
        guard let kid = entry.historyKid else { return }
        do {
            _ = try await api.deleteHistory(kid: kid)
            history.removeAll { $0.id == entry.id }
        } catch { }
    }

    func clearHistory() async {
        do {
            _ = try await api.clearHistory()
            history.removeAll()
        } catch { }
    }
}