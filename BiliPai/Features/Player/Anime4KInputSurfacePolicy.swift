import Foundation

/// 上游 anime4k/gl/Anime4KInputSurface.kt 的 Swift 对照：解码器输入 SurfaceTexture 缓冲尺寸门控与 GL 线程释放顺序。
struct Anime4KInputSurfaceState: Equatable {
    var externalTextureId: Int
    var bufferWidth: Int = 0
    var bufferHeight: Int = 0
    var released: Bool = false
    var listenerAttached: Bool = true
}

func applyAnime4KInputBufferSize(_ state: inout Anime4KInputSurfaceState, width: Int, height: Int) {
    if width > 0 && height > 0 { state.bufferWidth = width; state.bufferHeight = height }
}

/// 释放顺序：先摘监听，再释放 Surface，最后释放 SurfaceTexture；GL 线程退出后的兜底只归还 Surface/SurfaceTexture。
func releaseAnime4KInputSurface(_ state: inout Anime4KInputSurfaceState) -> [String] {
    if state.released { return [] }
    state.released = true
    state.listenerAttached = false
    return ["detach_listener", "release_surface", "release_surface_texture"]
}

func shouldCreateAnime4KInputSurfaceOnGlThread(isGlThread: Bool, alreadyReleased: Bool) -> Bool {
    isGlThread && !alreadyReleased
}