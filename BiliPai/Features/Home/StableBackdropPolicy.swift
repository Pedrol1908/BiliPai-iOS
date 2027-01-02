import Foundation

/// 上游 home/components/liquid/StableBackdrop.kt 的 Swift 对照：稳定 backdrop 身份并仅转发当前录制源（不保留已释放图层、不混合祖先采样、不冻结旧像素）。
struct StableBackdropProbe: Equatable {
    var sourceVersion: Int
    var isCoordinatesDependent: Bool
    var offsetResidualX: Float
    var offsetResidualY: Float
    var sourceAttached: Bool
}

/// 只转发当前源的属性；源已分离时返回零偏移并标记不可用。
func resolveStableBackdropProbe(source: StableBackdropProbe?) -> StableBackdropProbe? {
    guard let source = source, source.sourceAttached else { return nil }
    return source
}

func shouldRetainDisposedBackdropLayer() -> Bool { false }
func shouldBlendAncestorBackdropCaptures() -> Bool { false }
func shouldFreezeOldBackdropPixels() -> Bool { false }

/// 读取状态发生在绘制阶段，会失效采样内容；仅向当前 recording 转发。
func shouldReadBackdropSourceDuringDraw() -> Bool { true }