import Foundation

/// 上游 video/ui/components/BluetoothAvSyncCalibratorDialog.kt 的 Swift 对照：蓝牙音画同步校准弹窗（偏移范围与步进钳制、节拍周期、试听校准状态与重置）。
let BLUETOOTH_AV_SYNC_MIN_OFFSET_MS = -500
let BLUETOOTH_AV_SYNC_MAX_OFFSET_MS = 500
let BLUETOOTH_AV_SYNC_STEP_MS = 10
let BLUETOOTH_CALIBRATOR_BEAT_PERIOD_MS = 1000

struct BluetoothAvSyncCalibratorDialogSpec: Equatable {
    var offsetMs: Int
    var isCalibrating: Bool
    var beatPeriodMs: Int = BLUETOOTH_CALIBRATOR_BEAT_PERIOD_MS
    var canReset: Bool
    var stepMs: Int = BLUETOOTH_AV_SYNC_STEP_MS
}

func clampBluetoothAvSyncOffsetMs(_ offsetMs: Int) -> Int {
    min(max(offsetMs, BLUETOOTH_AV_SYNC_MIN_OFFSET_MS), BLUETOOTH_AV_SYNC_MAX_OFFSET_MS)
}

func resolveBluetoothAvSyncCalibratorDialogSpec(offsetMs: Int, isCalibrating: Bool) -> BluetoothAvSyncCalibratorDialogSpec {
    let clamped = clampBluetoothAvSyncOffsetMs(offsetMs)
    return BluetoothAvSyncCalibratorDialogSpec(offsetMs: clamped, isCalibrating: isCalibrating, canReset: clamped != 0)
}

func resolveBluetoothAvSyncAdjustedOffset(current: Int, stepDelta: Int) -> Int {
    clampBluetoothAvSyncOffsetMs(current + stepDelta * BLUETOOTH_AV_SYNC_STEP_MS)
}