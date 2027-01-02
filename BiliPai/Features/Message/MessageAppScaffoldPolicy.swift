import Foundation

/// 上游 message/MessageAppScaffold.kt 的 Swift 对照：消息页复用根容器静态壁纸与内容合成，不在列表内创建第二套媒体渲染器。
struct MessageAppScaffoldConfig: Equatable {
    var blurContentReadyDefault: Bool = true
    var replaysRootOwnedStaticWallpaper: Bool = true
    var ownsDynamicBackgroundRenderer: Bool = false
}

func resolveMessageAppScaffoldConfig(blurContentReady: Bool = true) -> MessageAppScaffoldConfig {
    _ = blurContentReady
    return MessageAppScaffoldConfig()
}

func shouldCreateSecondMediaRendererInMessageList() -> Bool { false }