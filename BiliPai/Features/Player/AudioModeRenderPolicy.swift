import Foundation

/// 上游 AudioModeRenderPolicy.kt 的 Swift 对照：音频模式/画中画时渲染控制项。
struct AudioModeRenderPolicy: Equatable {
    let showTopBar: Bool
    let showControlsContent: Bool
    let showCompactPipCoverOnly: Bool
}

enum AudioModeRenderPolicyResolver {
    static func resolveAudioModeRenderPolicy(isInPipMode: Bool) -> AudioModeRenderPolicy {
        if isInPipMode {
            return AudioModeRenderPolicy(showTopBar: false, showControlsContent: false, showCompactPipCoverOnly: true)
        }
        return AudioModeRenderPolicy(showTopBar: true, showControlsContent: true, showCompactPipCoverOnly: false)
    }
}