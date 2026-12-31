import Foundation

/// 上游 VideoHdrPresentationPolicy.kt 的 Swift 对照：HDR 内容窗口高光裕度与弹幕亮度压制系数。
struct VideoHdrPresentationState: Equatable {
    var isHdrContent: Bool = false
    var desiredHdrHeadroom: Float = 0
    var danmakuBrightnessFactor: Float = 1
}

enum VideoHdrPresentationPolicy {
    static let colorTransferST2084 = 6
    static let colorTransferHLG = 7

    static func isHdrColorTransfer(_ colorTransfer: Int) -> Bool {
        colorTransfer == colorTransferST2084 || colorTransfer == colorTransferHLG
    }

    static func resolveVideoHdrPresentationState(isHdrContent: Bool, controlsVisible: Bool, danmakuVisible: Bool, softenEnabled: Bool = true) -> VideoHdrPresentationState {
        if !isHdrContent || !softenEnabled { return VideoHdrPresentationState(isHdrContent: isHdrContent, desiredHdrHeadroom: 0, danmakuBrightnessFactor: 1) }
        if controlsVisible && danmakuVisible { return VideoHdrPresentationState(isHdrContent: true, desiredHdrHeadroom: 1.6, danmakuBrightnessFactor: 0.78) }
        if controlsVisible { return VideoHdrPresentationState(isHdrContent: true, desiredHdrHeadroom: 1.8, danmakuBrightnessFactor: 1) }
        if danmakuVisible { return VideoHdrPresentationState(isHdrContent: true, desiredHdrHeadroom: 2.5, danmakuBrightnessFactor: 0.78) }
        return VideoHdrPresentationState(isHdrContent: true, desiredHdrHeadroom: 0, danmakuBrightnessFactor: 1)
    }
}