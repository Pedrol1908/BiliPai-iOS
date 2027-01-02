import Foundation

/// 上游 settings/screen/PlaybackNetworkSettingsScreen.kt 的 Swift 对照：播放·网络与线路设置页（页面签名 headerBlurEnabled + onBack；底部内容内边距取导航栏；状态流：播放 CDN 偏好（默认 PlaybackCdnPreference.DEFAULT 的存储值，并以 fromStorageValue 反解）、弹性视频缓冲（初值取同步读取接口）、弱网降级提示开关（默认 true）、弱网自适学习状态（默认 WeakNetworkAdaptiveState()）、直播 CDN 主机（默认空）；高级区可折叠并含 DoH 端点（AppDohProvider/AppDohSettings + validateDohEndpoint 校验 + AppDohStore 持久化）；线路与测速区含 CdnAccelerationMode/并发预设/并行镜像模式/区域插件/传输运行时控制；代理区用 AppSegmentOption 切换；保存操作有 CancellationException 直抛与 AppStatusPill 提示）。
let PLAYBACK_NETWORK_DEFAULT_RESILIENT_BUFFER = true
let PLAYBACK_NETWORK_DEFAULT_WEAK_NETWORK_PROMPT = true

struct PlaybackNetworkSettingsStateSpec: Equatable {
    var playbackCdnPreferenceStorage: String = "DEFAULT"
    var resilientVideoBuffer: Bool = true
    var weakNetworkDegradePromptEnabled: Bool = true
    var weakNetworkAdaptiveLearningPresent: Bool = false
    var liveCdnHost: String? = nil
}

func resolvePlaybackNetworkInitialStateSpec(syncResilientBuffer: Bool) -> PlaybackNetworkSettingsStateSpec {
    var s = PlaybackNetworkSettingsStateSpec()
    s.resilientVideoBuffer = syncResilientBuffer
    return s
}

func resolvePlaybackNetworkWeakPromptDefaultSpec() -> Bool {
    PLAYBACK_NETWORK_DEFAULT_WEAK_NETWORK_PROMPT
}

func resolvePlaybackNetworkCdnPreferenceKindSpec(storageValue: String) -> String {
    storageValue == "DEFAULT" ? "DEFAULT" : storageValue
}

func resolvePlaybackNetworkDohEndpointValidationSpec(endpoint: String, valid: Bool) -> String? {
    valid ? nil : "doh_invalid_endpoint"
}

func shouldShowPlaybackNetworkAdvancedSectionSpec(expanded: Bool) -> Bool {
    expanded
}

func shouldRestartCdnTransferOnModeChangeSpec(newMode: String, oldMode: String) -> Bool {
    newMode != oldMode
}

func resolvePlaybackNetworkBottomPaddingSpec(navBarBottom: Float) -> Float {
    navBarBottom
}

func resolvePlaybackNetworkForeignDohProviderSpec(provider: String) -> String {
    provider == "SYSTEM" ? "system" : "custom"
}

func shouldPersistPlaybackNetworkSettingSpec(saving: Bool) -> Bool {
    saving
}

func shouldRethrowPlaybackNetworkCancelSpec() -> Bool {
    true
}

func resolvePlaybackNetworkConcurrencyPresetKeysSpec() -> [String] {
    ["AUTO", "BALANCED", "AGGRESSIVE"]
}

func shouldShowPlaybackNetworkWeakLearningStatsSpec(hasState: Bool) -> Bool {
    hasState
}

func resolvePlaybackNetworkResilientBufferValueSpec(enabled: Bool) -> String {
    enabled ? "on" : "off"
}

func shouldAllowPlaybackNetworkSaveSpec(isValid: Bool, saving: Bool) -> Bool {
    isValid && !saving
}

func resolvePlaybackNetworkProxyModeKeysSpec() -> [String] {
    ["OFF", "HTTP", "SOCKS5"]
}

func shouldShowPlaybackNetworkLiveCdnDefaultSpec(liveCdnHost: String?) -> Bool {
    liveCdnHost == nil || (liveCdnHost ?? "").isEmpty
}

func shouldUsePlaybackNetworkHeaderBlurSpec(headerBlurEnabled: Bool) -> Bool {
    headerBlurEnabled
}

func resolvePlaybackNetworkDiagnosticsTitleResourceSpec() -> String {
    "w16a_playback_network_diagnostics"
}

func shouldCollapsePlaybackNetworkAdvancedOnBackSpec() -> Bool {
    true
}

func resolvePlaybackNetworkTransferControlsSourceSpec() -> String {
    "CdnTransferControls"
}

func shouldKeepPlaybackNetworkStateAcrossRecomposeSpec() -> Bool {
    true
}

func shouldRefreshPlaybackNetworkRuntimeSpec() -> Bool {
    true
}

func resolvePlaybackNetworkModeLabelResourceSpec(mode: String) -> String {
    "playback_cdn_mode_\(mode.lowercased())"
}

func shouldEnablePlaybackNetworkDohEditSpec(currentProvider: String) -> Bool {
    currentProvider == "CUSTOM"
}

func resolvePlaybackNetworkDefaultCdnPreferenceSpec() -> String {
    "DEFAULT"
}

func shouldShowPlaybackNetworkNoProxyHintSpec(proxyMode: String) -> Bool {
    proxyMode == "OFF"
}