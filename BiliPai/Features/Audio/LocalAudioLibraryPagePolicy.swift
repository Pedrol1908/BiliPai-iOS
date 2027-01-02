import Foundation

/// 上游 audio/local/LocalAudioLibraryPage.kt 的 Swift 对照：本地音频库页（权限提示、引导卡、扫描进度横幅、空态与 4 个子页签选择状态）。
enum LocalAudioLibraryTabSpec: String, Equatable, CaseIterable { case songs = "SONGS", albums = "ALBUMS", folders = "FOLDERS", playlists = "PLAYLISTS" }

struct LocalAudioLibraryPageSpec: Equatable {
    var showsOnboardingCard: Bool
    var showsPermissionNotice: Bool
    var showsScanProgressBanner: Bool
    var showsEmptyState: Bool
    var selectedTab: LocalAudioLibraryTabSpec
    var trackCount: Int
}

func resolveLocalAudioLibraryPageSpec(hasPermission: Bool, isScanning: Bool, onboardingDismissed: Bool, trackCount: Int, selectedTab: LocalAudioLibraryTabSpec) -> LocalAudioLibraryPageSpec {
    LocalAudioLibraryPageSpec(showsOnboardingCard: !onboardingDismissed && trackCount == 0, showsPermissionNotice: !hasPermission, showsScanProgressBanner: isScanning, showsEmptyState: !isScanning && trackCount == 0, selectedTab: selectedTab, trackCount: max(trackCount, 0))
}