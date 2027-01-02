import Foundation

/// 上游 audio/player/SystemMediaPreferences.kt 的 Swift 对照：后台音频效果偏好、进程镜像快照与归一化决策。
enum PlayerAudioEffectPreset: String, CaseIterable, Equatable {
    case off = "OFF"
    case bassBoost = "BASS_BOOST"
    case virtualizer = "VIRTUALIZER"
    case equalizer = "EQUALIZER"
    case loudness = "LOUDNESS"
}

enum BluetoothMediaButtonBehavior: String, CaseIterable, Equatable {
    case queueTrack = "QUEUE_TRACK"
    case skipForward = "SKIP_FORWARD"
    case playPause = "PLAY_PAUSE"
}

struct BackgroundAudioEffectPreferences: Equatable {
    var preset: PlayerAudioEffectPreset = .off
    var amplification: Float = 1
    var devicePresets: [String: PlayerAudioEffectPreset] = [:]
    var bluetoothSafeGainEnabled: Bool = true
    var monoAudioEnabled: Bool = false
    var bluetoothDisconnectRewindEnabled: Bool = true
    var bluetoothMediaButtonBehavior: BluetoothMediaButtonBehavior = .queueTrack
    var loudnessNormalizationEnabled: Bool = false
    var audioFocusEnabled: Bool = true
}

struct AudioMirrorSnapshot: Equatable {
    var protectedLibrary: Bool = false
    var privateHistory: Bool = false
    var accountMid: Int64 = 0
    var preset: PlayerAudioEffectPreset = .off
    var amplification: Float = 1
    var superIslandMediaShareEnabled: Bool = false
    var monoAudioEnabled: Bool = false
    var bluetoothDisconnectRewindEnabled: Bool = true
    var bluetoothMediaButtonBehavior: BluetoothMediaButtonBehavior = .queueTrack
    var devicePresets: [String: PlayerAudioEffectPreset] = [:]
    var bluetoothSafeGainEnabled: Bool = true
    var headphoneHiResPolicyEnabled: Bool = false
    var loudnessNormalizationEnabled: Bool = false
    var audioFocusEnabled: Bool = true
    var sleepTimerFadeEnabled: Bool = false
    var sleepTimerFadeDurationSec: Int = 20
}

enum SystemMediaPreferencesKeys {
    static let libraryProtection = "protected_library"
    static let privateHistory = "private_history"
    static let audioEffectPreset = "audio_effect_preset"
    static let audioAmplification = "audio_amplification"
    static let devicePresets = "device_audio_presets"
    static let bluetoothSafeGain = "bt_safe_gain_enabled"
    static let monoAudioEnabled = "mono_audio_enabled"
    static let bluetoothDisconnectRewind = "bt_disconnect_rewind_enabled"
    static let bluetoothMediaButtonBehavior = "bt_media_button_behavior"
    static let headphoneHiResPolicy = "bt_headphone_hires_policy_enabled"
    static let superIslandMediaShare = "super_island_media_share_enabled"
    static let loudnessNormalization = "loudness_normalization_enabled"
    static let audioFocusEnabled = "audio_focus_enabled"
    static let sleepTimerFadeEnabled = "sleep_timer_fade_out_enabled"
    static let sleepTimerFadeDurationSec = "sleep_timer_fade_duration_sec"
}

/// 归一化后台音频偏好：放大倍率限制在 [0.5, 2.0]，无效预设回退 OFF。
func normalizeBackgroundAudioEffectPreferences(_ prefs: BackgroundAudioEffectPreferences) -> BackgroundAudioEffectPreferences {
    var result = prefs
    if !result.amplification.isFinite || result.amplification <= 0 { result.amplification = 1 }
    result.amplification = min(max(result.amplification, 0.5), 2.0)
    if !result.bluetoothSafeGainEnabled && result.amplification > 1 { result.amplification = 1 }
    return result
}

/// 合并基础镜像与后台音频偏好，保持未提供的字段不变。
func mergeAudioMirrorSnapshot(_ mirror: AudioMirrorSnapshot, preferences: BackgroundAudioEffectPreferences) -> AudioMirrorSnapshot {
    var result = mirror
    result.preset = preferences.preset
    result.amplification = preferences.amplification
    result.devicePresets = preferences.devicePresets
    result.bluetoothSafeGainEnabled = preferences.bluetoothSafeGainEnabled
    result.monoAudioEnabled = preferences.monoAudioEnabled
    result.bluetoothDisconnectRewindEnabled = preferences.bluetoothDisconnectRewindEnabled
    result.bluetoothMediaButtonBehavior = preferences.bluetoothMediaButtonBehavior
    result.loudnessNormalizationEnabled = preferences.loudnessNormalizationEnabled
    result.audioFocusEnabled = preferences.audioFocusEnabled
    return result
}

func resolveEffectiveBackgroundAudioPreset(mirror: AudioMirrorSnapshot, deviceId: String?) -> PlayerAudioEffectPreset {
    if let deviceId = deviceId, let preset = mirror.devicePresets[deviceId] { return preset }
    return mirror.preset
}

func resolveSleepTimerFadeConfig(fadeEnabled: Bool, fadeDurationSec: Int) -> (enabled: Bool, durationSec: Int) {
    (enabled: fadeEnabled, durationSec: min(max(fadeDurationSec, 5), 60))
}