import Foundation

/// 上游 home/components/GlassGravitySensor.kt 的 Swift 对照：玻璃重力高光方位量化（3° 一档共 120 档，投影重力不足 0.01 回退正上方档位，多使用者共享订阅、最后一个退出即停止）。
let GRAVITY_HIGHLIGHT_QUANTIZE_DEGREES = 3
let GRAVITY_HIGHLIGHT_SECTOR_COUNT = 360 / GRAVITY_HIGHLIGHT_QUANTIZE_DEGREES
let GRAVITY_HIGHLIGHT_UPWARD_SECTOR = 270 / GRAVITY_HIGHLIGHT_QUANTIZE_DEGREES
let GRAVITY_MIN_PROJECTED_SQUARED: Float = 0.01

func quantizeGravityHighlightSector(gravityX: Float, gravityY: Float) -> Int {
    if gravityX * gravityX + gravityY * gravityY <= GRAVITY_MIN_PROJECTED_SQUARED { return GRAVITY_HIGHLIGHT_UPWARD_SECTOR }
    let sectorRadians = 2 * Float.pi / Float(GRAVITY_HIGHLIGHT_SECTOR_COUNT)
    let sector = Int((atan2(gravityY, gravityX) / sectorRadians).rounded())
    let mod = sector % GRAVITY_HIGHLIGHT_SECTOR_COUNT
    return mod < 0 ? mod + GRAVITY_HIGHLIGHT_SECTOR_COUNT : mod
}

func shouldStartGravitySensorSubscription(activeConsumersBefore: Int) -> Bool { activeConsumersBefore == 0 }
func shouldStopGravitySensorSubscription(activeConsumersAfter: Int) -> Bool { activeConsumersAfter <= 0 }