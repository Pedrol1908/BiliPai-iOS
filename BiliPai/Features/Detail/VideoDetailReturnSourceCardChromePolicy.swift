import Foundation

/// 上游 video/screen/VideoDetailReturnSourceCardChrome.kt 的 Swift 对照：详情返回源卡片装饰（原生信息裁剪优先录制边界否则按图层/卡片缩放、快照优先于 ViewInfo 的标题 UP 名回退、着色信息面、播放媒体 alpha = 1 - 源装饰 alpha 与密度缩放钳制）。
struct VideoDetailNativeInfoCropSpec: Equatable { var x: Float; var y: Float; var width: Float; var height: Float }

func resolveVideoDetailNativeInfoCropSpec(infoX: Float, infoY: Float, infoWidth: Float, infoHeight: Float, cardWidth: Float, cardHeight: Float, layerWidth: Int, layerHeight: Int, recordedBounds: VideoDetailNativeInfoCropSpec?) -> VideoDetailNativeInfoCropSpec {
    if let recorded = recordedBounds, recorded.width > 1, recorded.height > 1 { return recorded }
    if cardWidth <= 1 || cardHeight <= 1 || layerWidth <= 1 || layerHeight <= 1 { return VideoDetailNativeInfoCropSpec(x: 0, y: 0, width: 0, height: 0) }
    let scaleX = Float(layerWidth) / cardWidth
    let scaleY = Float(layerHeight) / cardHeight
    return VideoDetailNativeInfoCropSpec(x: infoX * scaleX, y: infoY * scaleY, width: infoWidth * scaleX, height: infoHeight * scaleY)
}

struct VideoDetailReturnSourceCardChromeModelSpec: Equatable {
    var title: String
    var ownerName: String
    var viewText: String
    var danmakuText: String
    var durationText: String
    var followed: Bool
    var recommendationReason: String
    var usesTintedInfoSurface: Bool
    var borderWidthDp: Float
}

func resolveVideoDetailReturnSourceCardChromeModelSpec(snapshotTitle: String?, snapshotOwnerName: String?, viewText: String, danmakuText: String, durationText: String, followed: Bool, recommendationReason: String, infoTitle: String?, infoOwnerName: String?, useTintedInfoSurface: Bool, snapshotAvailable: Bool) -> VideoDetailReturnSourceCardChromeModelSpec? {
    if snapshotAvailable {
        let title = (snapshotTitle ?? "").isEmpty ? (infoTitle ?? "") : (snapshotTitle ?? "")
        let owner = (snapshotOwnerName ?? "").isEmpty ? (infoOwnerName ?? "") : (snapshotOwnerName ?? "")
        if title.isEmpty && owner.isEmpty { return nil }
        return VideoDetailReturnSourceCardChromeModelSpec(title: title, ownerName: owner, viewText: viewText, danmakuText: danmakuText, durationText: durationText, followed: followed, recommendationReason: recommendationReason, usesTintedInfoSurface: useTintedInfoSurface, borderWidthDp: useTintedInfoSurface ? 0.4 : 0)
    }
    guard let infoTitle = infoTitle, let infoOwnerName = infoOwnerName else { return nil }
    return VideoDetailReturnSourceCardChromeModelSpec(title: infoTitle, ownerName: infoOwnerName, viewText: "", danmakuText: "", durationText: "", followed: false, recommendationReason: "", usesTintedInfoSurface: useTintedInfoSurface, borderWidthDp: useTintedInfoSurface ? 0.4 : 0)
}

func resolveVideoDetailNowPlayingMediaAlphaSpec(ownsNowPlayingTransition: Bool, isCommittedCardReturn: Bool, isIdlePhase: Bool, sourceChromeAlpha: Float) -> Float {
    if !ownsNowPlayingTransition { return 1 }
    if isCommittedCardReturn && isIdlePhase { return 0 }
    return 1 - sourceChromeAlpha
}

func resolveVideoDetailReturnCoverChromeDensityScaleSpec(sourceScale: Float) -> Float {
    min(max(sourceScale, 0.6), 1.4)
}