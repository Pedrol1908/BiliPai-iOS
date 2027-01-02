import Foundation

/// 上游 anime4k/gl/Anime4KGLSurfaceView.kt 的 Swift 对照：GLES 3.0 输出 Surface 配置（RGBA8、透明像素格式、媒体覆盖 Z 序、暂停保留 EGL 上下文、仅按需渲染）。
struct Anime4KGLSurfaceConfig: Equatable {
    var eglContextClientVersion: Int = 3
    var redSize: Int = 8
    var greenSize: Int = 8
    var blueSize: Int = 8
    var alphaSize: Int = 8
    var depthSize: Int = 0
    var stencilSize: Int = 0
    var pixelFormatTranslucent: Bool = true
    var zOrderMediaOverlay: Bool = true
    var preserveEGLContextOnPause: Bool = true
    var renderModeWhenDirty: Bool = true
}

func resolveAnime4KGLSurfaceConfig() -> Anime4KGLSurfaceConfig { Anime4KGLSurfaceConfig() }

/// 回调回到主线程投递（Surface 变化/首帧/管线错误均 post）。
func shouldPostAnime4KGLSurfaceCallbackToMain() -> Bool { true }

/// 切换算法/模型后先 queueEvent 更新配置，再 requestRender，避免旧帧请求先行消费导致停帧。
func resolveAnime4KConfigUpdateOrder() -> [String] { ["queueEvent.setConfig", "requestRender"] }