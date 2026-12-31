import Foundation

/// 上游 Anime4KOutputPolicy.kt 的 Swift 对照：Anime4K 管线旁路原因与 HDR/Dolby Vision/GL 可用性判定。
enum Anime4KBypassReason: Equatable {
    case none, disabled, glUnavailable, hdrOrDolbyVision, pictureInPicture, audioOnly, hostNotStarted
}

struct Anime4KOutputDecision: Equatable {
    let shouldUsePipeline: Bool
    let bypassReason: Anime4KBypassReason
}

enum Anime4KOutputPolicy {
    // Media3 C.COLOR_TRANSFER_ST2084 / COLOR_TRANSFER_HLG
    static let colorTransferSt2084 = 6
    static let colorTransferHlg = 7

    static func isAnime4kHdrOrDolbyVision(colorTransfer: Int, sampleMimeType: String?) -> Bool {
        if colorTransfer == colorTransferSt2084 || colorTransfer == colorTransferHlg { return true }
        return (sampleMimeType ?? "").lowercased() == "video/dolby-vision"
    }

    static func resolveAnime4KOutputDecision(pluginEnabled: Bool, glAvailable: Bool, colorTransfer: Int, sampleMimeType: String?, isInPipMode: Bool, isAudioOnly: Bool, hostLifecycleStarted: Bool) -> Anime4KOutputDecision {
        let reason: Anime4KBypassReason
        if !pluginEnabled { reason = .disabled }
        else if !glAvailable { reason = .glUnavailable }
        else if isAnime4kHdrOrDolbyVision(colorTransfer: colorTransfer, sampleMimeType: sampleMimeType) { reason = .hdrOrDolbyVision }
        else if isInPipMode { reason = .pictureInPicture }
        else if isAudioOnly { reason = .audioOnly }
        else if !hostLifecycleStarted { reason = .hostNotStarted }
        else { reason = .none }
        return Anime4KOutputDecision(shouldUsePipeline: reason == .none, bypassReason: reason)
    }

    /// Android 侧原本读取 ActivityManager.deviceConfigurationInfo.reqGlEsVersion；iOS 侧由调用方传入等效 GLES 版本。
    static func isAnime4KGles3Available(glEsVersion: Int) -> Bool {
        glEsVersion >= 0x30000
    }
}