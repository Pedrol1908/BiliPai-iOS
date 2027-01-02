import Foundation

/// 上游 video/ui/components/PlayerAudioBluetoothDialog.kt 的 Swift 对照：播放器音频与蓝牙设置弹窗（音量 1..3 增益步进 0.05、AV 同步 10ms 吸附、单声道/安全增益/断连回退开关）。
let PLAYER_AUDIO_GAIN_MIN: Float = 1
let PLAYER_AUDIO_GAIN_MAX: Float = 3
let PLAYER_AUDIO_GAIN_SLIDER_STEPS = 39
let PLAYER_AUDIO_SYNC_SLIDER_STEPS = 23

struct PlayerAudioBluetoothDialogSpec: Equatable {
    var volumeGain: Float
    var volumeGainPercent: Int
    var syncOffsetMs: Int
    var monoAudio: Bool
    var bluetoothSafeGain: Bool
    var disconnectRewind: Bool
    var headphoneHiResPolicy: Bool
    var canCalibrateSync: Bool
    var showsResetSync: Bool
}

func snapPlayerAudioSyncOffset(_ rawMs: Float) -> Int {
    let stepped = Int((rawMs / Float(BLUETOOTH_AV_SYNC_STEP_MS)).rounded()) * BLUETOOTH_AV_SYNC_STEP_MS
    return clampBluetoothAvSyncOffsetMs(stepped)
}

func resolvePlayerAudioBluetoothDialogSpec(volume: Float, syncOffsetMs: Int, monoAudio: Bool, safeGain: Bool, disconnectRewind: Bool, hiResPolicy: Bool, hasAudioSyncSetter: Bool) -> PlayerAudioBluetoothDialogSpec {
    let clampedVolume = min(max(volume, 0), PLAYER_AUDIO_GAIN_MAX)
    let offset = clampBluetoothAvSyncOffsetMs(syncOffsetMs)
    return PlayerAudioBluetoothDialogSpec(volumeGain: clampedVolume, volumeGainPercent: Int((clampedVolume * 100).rounded()), syncOffsetMs: offset, monoAudio: monoAudio, bluetoothSafeGain: safeGain, disconnectRewind: disconnectRewind, headphoneHiResPolicy: hiResPolicy, canCalibrateSync: hasAudioSyncSetter, showsResetSync: hasAudioSyncSetter && offset != 0)
}