import Foundation

/// 上游 settings/screen/PlaybackSettingsScreen.kt 的 Swift 对照：播放设置页（五个分页 PlaybackSettingsPage：PLAYBACK 播放器与画质、FULLSCREEN 全屏与手势、COMMENTS 评论与内容、DECODER 视频解码、DIAGNOSTICS 播放器诊断，各含默认标题与文案键 playback_settings_title/pb_page_fullscreen/pb_page_comments/pb_page_decoder/pb_page_diagnostics；页面参数 viewModel、onBack、page 默认 PLAYBACK；详情导航目标 SettingsSearchTarget.PLAYBACK 并附 Network 详情；若导航至 Network 则渲染 PlaybackNetworkSettingsPage(headerBlurEnabled, onBack) 并提前返回；屏幕标题取导航页标题或分页本地化标题；返回 common_back；底部内边距为导航栏高度；SettingsPageScaffold 外部滚动宿主、externalContentHandlesTopPadding=true、topBarBlurEnabled=state.headerBlurEnabled；液态玻璃由 homeConfiguration.isLiquidGlassEnabled 提供）；小窗偏好五组 PlaybackMiniPlayerGroup（BACKGROUND/NOW_PLAYING_BAR 底部播放条 w9u_mini_group_now_playing_bar/AUDIO 听视频与音效 w9u_mini_group_audio/BLUETOOTH_AUDIO 耳机与蓝牙 w9u_mini_group_bluetooth_audio/PICTURE_IN_PICTURE 画中画 w9u_mini_group_pip，itemKey 以 PLAYBACK_MINI_PLAYER 为前缀，未知设置回退 BACKGROUND）；全屏偏好十组 PlaybackFullscreenGroup（DOUBLE_TAP/PORTRAIT/SWIPE/ORIENTATION/CONTROLS/LAYOUT/AMBIENT_AND_AUTO_FULLSCREEN/BUTTONS_AND_SCREENSHOT/PLAYBACK_INFO/PROGRESS，itemKey 以 PLAYBACK_FULLSCREEN 为前缀，未知回退 DOUBLE_TAP）；系统亮度控制 PlaybackSystemBrightnessControl 含可写系统设置判定；播放诊断区、长按倍速提示外观预览、长按滑动倍速实时预览、音乐歌词样式实时预览、收起偏好与竖屏收起实时预览；本地化枚举：小窗模式 OFF/IN_APP_ONLY/SYSTEM_PIP/IN_APP_AND_SYSTEM_PIP 标签与说明、蓝牙媒体键 QUEUE_TRACK/SMART_VIDEO_SEEK/SEEK_15S、音乐主题色九项 FOLLOW_COVER/FOLLOW_APP_THEME/MIDNIGHT_BLUE/SAKURA_ROSE/EMERALD_MIST/AMBER_GLOW/VIOLET_DUSK/OBSIDIAN_PURE/CUSTOM、弧形歌词倾斜 SOFT/STANDARD/VIVID 与方向 LEFT/RIGHT、省流模式 OFF/MOBILE_ONLY/ALWAYS、画质选项 126 映射杜比视界、音质/标签尺寸/平板面板宽/平板次级页签/全屏模式/全屏比例/自动退出全屏/截图手势/截图捕获/章节显示与章节条位置本地化）。
enum PlaybackSettingsScreenSpecPage: String, CaseIterable {
    case playback = "PLAYBACK"
    case fullscreen = "FULLSCREEN"
    case comments = "COMMENTS"
    case decoder = "DECODER"
    case diagnostics = "DIAGNOSTICS"
}

struct PlaybackSettingsScreenSpecPageInfo: Equatable {
    let defaultTitle: String
    let titleKey: String
}

enum PlaybackSettingsScreenSpecMiniPlayerGroup: String, CaseIterable {
    case background = "BACKGROUND"
    case nowPlayingBar = "NOW_PLAYING_BAR"
    case audio = "AUDIO"
    case bluetoothAudio = "BLUETOOTH_AUDIO"
    case pictureInPicture = "PICTURE_IN_PICTURE"
}

enum PlaybackSettingsScreenSpecFullscreenGroup: String, CaseIterable {
    case doubleTap = "DOUBLE_TAP"
    case portrait = "PORTRAIT"
    case swipe = "SWIPE"
    case orientation = "ORIENTATION"
    case controls = "CONTROLS"
    case layout = "LAYOUT"
    case ambientAndAutoFullscreen = "AMBIENT_AND_AUTO_FULLSCREEN"
    case buttonsAndScreenshot = "BUTTONS_AND_SCREENSHOT"
    case playbackInfo = "PLAYBACK_INFO"
    case progress = "PROGRESS"
}

func resolvePlaybackSettingsScreenSpecPageInfo(_ page: PlaybackSettingsScreenSpecPage) -> PlaybackSettingsScreenSpecPageInfo {
    switch page {
    case .playback: return PlaybackSettingsScreenSpecPageInfo(defaultTitle: "播放器与画质", titleKey: "playback_settings_title")
    case .fullscreen: return PlaybackSettingsScreenSpecPageInfo(defaultTitle: "全屏与手势", titleKey: "pb_page_fullscreen")
    case .comments: return PlaybackSettingsScreenSpecPageInfo(defaultTitle: "评论与内容", titleKey: "pb_page_comments")
    case .decoder: return PlaybackSettingsScreenSpecPageInfo(defaultTitle: "视频解码", titleKey: "pb_page_decoder")
    case .diagnostics: return PlaybackSettingsScreenSpecPageInfo(defaultTitle: "播放器诊断", titleKey: "pb_page_diagnostics")
    }
}

func resolvePlaybackSettingsScreenSpecMiniPlayerGroupItemKey(_ group: PlaybackSettingsScreenSpecMiniPlayerGroup) -> String {
    group == .background ? "PLAYBACK_MINI_PLAYER" : "PLAYBACK_MINI_PLAYER_" + group.rawValue.lowercased()
}

func resolvePlaybackSettingsScreenSpecMiniPlayerGroupForSetting(_ settingId: String?) -> PlaybackSettingsScreenSpecMiniPlayerGroup {
    guard let settingId = settingId else { return .background }
    switch settingId {
    case "playback.stop_playback_on_exit", "playback.background_playback_enabled", "playback.audio_focus_enabled", "playback.super_island_media_share_enabled", "playback.mini_player_mode": return .background
    case "playback.return_home_from_video_chain", "playback.audio_now_playing_bar_enabled", "playback.audio_now_playing_bar_opens_audio_mode", "playback.audio_now_playing_bar_delete_button", "playback.audio_now_playing_bar_immersive_enabled": return .nowPlayingBar
    case "playback.loudness_normalization_enabled", "playback.sleep_timer_fade_out_enabled", "playback.sleep_timer_fade_duration_sec", "playback.audio_spectrum_enabled", "playback.startup_auto_play_enabled", "playback.listen_video_auto_resume", "playback.listen_video_visible_sections", "playback.listen_video_default_section", "playback.music_player_ui_style", "playback.podcast_video_preview_enabled", "playback.music_lyrics_ui_style", "playback.music_theme_color_mode": return .audio
    case "playback.bluetooth_mono_audio_enabled", "playback.bluetooth_safe_gain_enabled", "playback.bluetooth_disconnect_rewind_enabled", "playback.bluetooth_headphone_hires_policy_enabled", "playback.bluetooth_media_button_behavior": return .bluetoothAudio
    case "playback.pip_no_danmaku_enabled", "playback.audio_mode_auto_pip_enabled": return .pictureInPicture
    default: return .background
    }
}

func resolvePlaybackSettingsScreenSpecFullscreenGroupItemKey(_ group: PlaybackSettingsScreenSpecFullscreenGroup) -> String {
    group == .doubleTap ? "PLAYBACK_FULLSCREEN" : "PLAYBACK_FULLSCREEN_" + group.rawValue.lowercased()
}

func resolvePlaybackSettingsScreenSpecFullscreenGroupForSetting(_ settingId: String?) -> PlaybackSettingsScreenSpecFullscreenGroup {
    guard let settingId = settingId else { return .doubleTap }
    if ["playback.seek_forward_seconds", "playback.seek_backward_seconds", "playback.double_tap_jump_ahead_enabled", "playback.two_finger_chapter_skip_enabled"].contains(settingId) { return .doubleTap }
    if ["playback.portrait_player_collapse_mode", "playback.video_detail_chrome_scroll_hide_enabled", "playback.pause_on_player_collapse_enabled", "playback.portrait_swipe_to_fullscreen_enabled", "playback.video_page_story", "playback.direct_portrait_story_entry", "playback.portrait_only_vertical_recommendations", "playback.launch_to_portrait_feed_on_startup", "playback.portrait_swipe_down_minimize_enabled"].contains(settingId) { return .portrait }
    if ["playback.collection_swipe_switch_enabled", "playback.center_swipe_to_fullscreen_enabled", "playback.slide_volume_brightness_enabled", "playback.set_system_brightness_enabled", "playback.fullscreen_swipe_seek_enabled", "playback.swipe_seek_seconds", "playback.fullscreen_swipe_up_more_enabled", "playback.pinch_zoom_snap_and_badge_enabled"].contains(settingId) { return .swipe }
    if ["playback.auto_rotate_enabled", "playback.landscape_hold_enabled", "playback.horizontal_adaptation_enabled", "playback.landscape_back_shows_comments"].contains(settingId) { return .orientation }
    if ["playback.player_control_visibility.show_cast_button", "playback.player_control_visibility.show_follow_button", "playback.player_control_visibility.compact_player_chrome", "playback.remember_player_adjustments", "playback.rotation_sensitivity", "playback.controls_timeout", "playback.danmaku_refresh_mode"].contains(settingId) { return .controls }
    if ["playback.tablet_comment_panel_width_preset", "playback.tablet_secondary_default_tab", "playback.tablet_secondary_danmaku_actions_enabled", "playback.fullscreen_mode", "playback.fullscreen_aspect_ratio", "playback.fullscreen_gesture_reverse"].contains(settingId) { return .layout }
    if ["playback.video_ambient_settings.enabled", "playback.video_ambient_settings.strength", "playback.video_ambient_settings.power_saving", "playback.portrait_letterbox_ambient_haze", "playback.immersive_video_page_status_bar", "playback.auto_enter_fullscreen", "playback.auto_exit_fullscreen_mode"].contains(settingId) { return .ambientAndAutoFullscreen }
    if ["playback.show_center_playback_button", "playback.show_fullscreen_lock_button", "playback.show_fullscreen_screenshot_button", "playback.app_gesture_screenshot_enabled", "playback.app_screenshot_gesture_mode", "playback.app_screenshot_capture_mode", "playback.app_screenshot_watermark_enabled", "playback.global_screenshot_share_overlay_enabled"].contains(settingId) { return .buttonsAndScreenshot }
    if ["playback.show_online_count", "playback.show_fullscreen_battery_level", "playback.show_fullscreen_time", "playback.fullscreen_action_counts", "playback.show_fullscreen_action_items"].contains(settingId) { return .playbackInfo }
    if ["playback.chapter_display_mode", "playback.chapter_bar_position", "playback.bottom_progress_behavior", "playback.progress_peak_danmaku_enabled", "playback.progress_fine_scrubbing_enabled", "playback.progress_snap_and_origin_cancel_enabled", "playback.progress_relative_drag_enabled"].contains(settingId) { return .progress }
    return .doubleTap
}

func resolvePlaybackSettingsScreenSpecSectionTitleKey(_ group: PlaybackSettingsScreenSpecMiniPlayerGroup) -> String? {
    switch group {
    case .nowPlayingBar: return "w9u_mini_group_now_playing_bar"
    case .audio: return "w9u_mini_group_audio"
    case .bluetoothAudio: return "w9u_mini_group_bluetooth_audio"
    case .pictureInPicture: return "w9u_mini_group_pip"
    case .background: return nil
    }
}

func shouldShowPlaybackSettingsScreenSpecNetworkPage(requestedPage: String?) -> Bool {
    requestedPage == "Network"
}

func resolvePlaybackSettingsScreenSpecTitleKey(navigationPageTitleKey: String?, fallbackPage: PlaybackSettingsScreenSpecPage) -> String {
    navigationPageTitleKey ?? resolvePlaybackSettingsScreenSpecPageInfo(fallbackPage).titleKey
}

func resolvePlaybackSettingsScreenSpecMiniPlayerLabelKey(mode: String) -> String {
    switch mode {
    case "IN_APP_ONLY": return "pb_enum_mini_in_app_label"
    case "SYSTEM_PIP": return "pb_enum_mini_pip_label"
    case "IN_APP_AND_SYSTEM_PIP": return "pb_enum_mini_both_label"
    default: return "pb_enum_mini_off_label"
    }
}

func resolvePlaybackSettingsScreenSpecMiniPlayerDescriptionKey(mode: String) -> String {
    switch mode {
    case "IN_APP_ONLY": return "pb_enum_mini_in_app_desc"
    case "SYSTEM_PIP": return "pb_enum_mini_pip_desc"
    case "IN_APP_AND_SYSTEM_PIP": return "pb_enum_mini_both_desc"
    default: return "pb_enum_mini_off_desc"
    }
}

func resolvePlaybackSettingsScreenSpecMediaButtonDescriptionKey(behavior: String) -> String {
    switch behavior {
    case "SMART_VIDEO_SEEK": return "pb_enum_media_btn_smart_desc"
    case "SEEK_15S": return "pb_enum_media_btn_seek_desc"
    default: return "pb_enum_media_btn_queue_desc"
    }
}

func resolvePlaybackSettingsScreenSpecMusicThemeLabelKey(mode: String) -> String {
    switch mode {
    case "FOLLOW_APP_THEME": return "pb_enum_theme_app"
    case "MIDNIGHT_BLUE": return "pb_enum_theme_blue"
    case "SAKURA_ROSE": return "pb_enum_theme_sakura"
    case "EMERALD_MIST": return "pb_enum_theme_emerald"
    case "AMBER_GLOW": return "pb_enum_theme_amber"
    case "VIOLET_DUSK": return "pb_enum_theme_violet"
    case "OBSIDIAN_PURE": return "pb_enum_theme_obsidian"
    case "CUSTOM": return "pb_enum_theme_custom"
    default: return "pb_enum_theme_cover"
    }
}

func resolvePlaybackSettingsScreenSpecArcTiltLabelKey(intensity: String) -> String {
    intensity == "SOFT" ? "pb_enum_arc_tilt_soft" : (intensity == "VIVID" ? "pb_enum_arc_tilt_vivid" : "pb_enum_arc_tilt_standard")
}

func resolvePlaybackSettingsScreenSpecArcCurveLabelKey(direction: String) -> String {
    direction == "RIGHT" ? "pb_enum_arc_curve_right" : "pb_enum_arc_curve_left"
}

func resolvePlaybackSettingsScreenSpecDataSaverDescriptionKey(mode: String) -> String {
    switch mode {
    case "MOBILE_ONLY": return "pb_enum_data_saver_mobile_desc"
    case "ALWAYS": return "pb_enum_data_saver_always_desc"
    default: return "pb_enum_data_saver_off_desc"
    }
}

func resolvePlaybackSettingsScreenSpecQualityOptionLabelKey(value: Int) -> String? {
    value == 126 ? "pb_opt_quality_dolby_vision" : nil
}

func shouldRequireSystemSettingsWritePermission(canWriteSystemSettings: Bool) -> Bool {
    !canWriteSystemSettings
}