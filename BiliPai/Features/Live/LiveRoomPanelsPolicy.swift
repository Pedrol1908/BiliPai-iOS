import Foundation

/// 上游 live/LiveRoomPanels.kt 的 Swift 对照：直播间面板开关状态、超聊/聊天菜单窗口焦点跟踪与播放器输入屏蔽判定。
struct LiveRoomPanelsState: Equatable {
    var showSendDanmakuSheet: Bool = false
    var showEmoticonSheet: Bool = false
    var showDanmakuSettingsDialog: Bool = false
    var showPlayerInfoDialog: Bool = false
    var showShutdownTimerDialog: Bool = false
    var showUnfollowConfirmDialog: Bool = false
    var showContributionRankSheet: Bool = false
    var showMoreRoomsSheet: Bool = false
    var showShareMessageSheet: Bool = false
    var showBlockDialog: Bool = false
    var showVolumeDialog: Bool = false
    var showPlaybackPreferences: Bool = false
    var showStreamSourceSheet: Bool = false
    var controlMenuOpen: Bool = false
    var superChatWindowFocused: Bool = false
    var chatMenuWindowFocused: Bool = false
    var superChatWindowAttached: Bool = false
    var chatMenuWindowAttached: Bool = false
    var medalVisible: Bool = false
    var fansPanelUrl: String? = nil

    var chatWindowFocused: Bool { superChatWindowFocused || chatMenuWindowFocused }

    /// 控制菜单、任一附着的聊天窗口或任一面板打开时屏蔽播放器输入。
    var blocksPlayerInput: Bool {
        controlMenuOpen || superChatWindowAttached || chatMenuWindowAttached || showDanmakuSettingsDialog || showStreamSourceSheet || showVolumeDialog || showPlaybackPreferences || showPlayerInfoDialog || showShutdownTimerDialog || showMoreRoomsSheet || showShareMessageSheet || showBlockDialog
    }

    /// 只有当前窗口身份相同才在 detach 时清空焦点状态。
    mutating func onSuperChatWindow(attached: Bool, isSameWindow: Bool = true) {
        if attached { superChatWindowAttached = true; superChatWindowFocused = true }
        else if isSameWindow { superChatWindowAttached = false; superChatWindowFocused = false }
    }

    mutating func onChatMenuWindow(attached: Bool, isSameWindow: Bool = true) {
        if attached { chatMenuWindowAttached = true; chatMenuWindowFocused = true }
        else if isSameWindow { chatMenuWindowAttached = false; chatMenuWindowFocused = false }
    }
}

func shouldBlockLivePlayerInput(_ panels: LiveRoomPanelsState) -> Bool { panels.blocksPlayerInput }
func shouldShowLiveChatWindowFocused(_ panels: LiveRoomPanelsState) -> Bool { panels.chatWindowFocused }