import Foundation

/// 上游 bangumi/BangumiPlayerFactory.kt 的 Swift 对照：番剧播放器工厂（主线程 Looper、扩展渲染模式 ON、音频渲染器工厂、解码偏好/诊断、动态调度与页面绑定分离）。
struct BangumiPlayerBuildSpec: Equatable {
    var looperIsMain: Bool = true
    var extensionRendererModeOn: Bool = true
    var usesAudioRenderersFactory: Bool = true
    var appliesVideoDecoderPreference: Bool = true
    var usesDynamicScheduling: Bool = true
    var appliesAppPlaybackDefaults: Bool = true
    var appliesVideoDecoderDiagnostics: Bool = true
    var bindingRequiresMainThread: Bool = true
    var constructionMayRunInBackground: Bool = true
}

func resolveBangumiPlayerBuildSpec(hasContext: Bool) -> BangumiPlayerBuildSpec? {
    hasContext ? BangumiPlayerBuildSpec() : nil
}