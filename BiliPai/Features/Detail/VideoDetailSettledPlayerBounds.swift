import Foundation

/// 上游 VideoDetailSettledPlayerBounds.kt 的 Swift 对照：卡片过渡/连续形变期间冻结详情播放器边界，避免过渡帧使用未落定坐标。
enum VideoCardTransitionExposure: Equatable {
    case idle, opening, backPreview, returning, restoring, settledHidden
}

func shouldFreezeVideoDetailPlayerBounds(continuousPlayerMorphing: Bool, ownsCardTransition: Bool, committedCardReturn: Bool, exposure: VideoCardTransitionExposure) -> Bool {
    if continuousPlayerMorphing || committedCardReturn { return true }
    if !ownsCardTransition { return false }
    switch exposure {
    case .opening, .backPreview, .returning, .restoring: return true
    case .idle, .settledHidden: return false
    }
}