import Foundation

/// 上游 audio/screen/Music3DCoverFlow.kt 的 Swift 对照：3D 封面流（拖动目标按偏移/间距四舍五入与右到左方向翻转、预览位移 -1/0/+1 与点击目标归位）。
func musicCoverDragTargetSpec(source: Int, count: Int, offset: Float, spacing: Float, rightToLeft: Bool) -> Int {
    if source < 0 || source >= count || spacing <= 0 { return source }
    let direction = rightToLeft ? -1 : 1
    let steps = Int((abs(offset) / spacing).rounded()) * (offset < 0 ? -1 : 1)
    return min(max(source + steps * direction, 0), count - 1)
}

func musicCoverPreviewShiftSpec(page: Int, source: Int, target: Int) -> Float {
    if source < 0 || target < 0 { return 0 }
    if target > source && page >= source + 1 && page <= target { return -1 }
    if target < source && page >= target && page < source { return 1 }
    return 0
}

func musicCoverTapTargetSpec(center: Int, x: Float, left: Float, width: Float, count: Int, rightToLeft: Bool) -> Int {
    guard width > 0, count > 0 else { return center }
    let fraction = min(max((x - left) / width, 0), 0.9999)
    let offset = Int(fraction * Float(count))
    let index = rightToLeft ? center + (count - 1 - offset) : center + offset
    return min(max(index, 0), count - 1)
}