import Foundation

/// 上游 video/ui/section/VideoOutputRouter.kt 的 Swift 对照：播放器唯一视频输出路由（直出 PlayerView / Anime4K 输入 surface）状态机。
enum VideoOutputRoute: Equatable {
    case none, direct, anime4k
}

struct VideoOutputSurfaceToken: Equatable, Hashable {
    let id: Int
}

enum VideoOutputRouterAction: Equatable {
    case detachDirectPlayer
    case bindAnime4kSurface(VideoOutputSurfaceToken)
    case clearAnime4kSurface
    case rebindDirectSurface
}

final class VideoOutputRouterState {
    private(set) var released = false
    private(set) var usingAnime4K = false
    private(set) var boundAnime4kSurface: VideoOutputSurfaceToken?
    private var directViewAvailable = false
    private var inputSurface: VideoOutputSurfaceToken?
    private var shouldBindDirect = false
    private var shouldUseAnime4K = false

    var route: VideoOutputRoute {
        if usingAnime4K { return .anime4k }
        if directViewAvailable { return .direct }
        return .none
    }

    @discardableResult
    func update(directViewAvailable: Bool, inputSurface: VideoOutputSurfaceToken?, shouldBindDirectPlayerView: Bool, shouldUseAnime4K: Bool) -> [VideoOutputRouterAction] {
        if released { return [] }
        self.directViewAvailable = directViewAvailable
        self.inputSurface = inputSurface
        self.shouldBindDirect = shouldBindDirectPlayerView
        self.shouldUseAnime4K = shouldUseAnime4K
        return applyRoute()
    }

    func rebindDirectSurfaceIfNeeded() -> [VideoOutputRouterAction] {
        if released { return [] }
        if !usingAnime4K && shouldBindDirect && directViewAvailable { return [.rebindDirectSurface] }
        return []
    }

    func release() -> [VideoOutputRouterAction] {
        if released { return [] }
        released = true
        var actions: [VideoOutputRouterAction] = []
        if boundAnime4kSurface != nil { actions.append(.clearAnime4kSurface) }
        usingAnime4K = false
        boundAnime4kSurface = nil
        inputSurface = nil
        directViewAvailable = false
        return actions
    }

    private func applyRoute() -> [VideoOutputRouterAction] {
        if shouldUseAnime4K, let surface = inputSurface {
            if usingAnime4K && boundAnime4kSurface == surface { return [] }
            var actions: [VideoOutputRouterAction] = []
            if directViewAvailable { actions.append(.detachDirectPlayer) }
            if boundAnime4kSurface != nil { actions.append(.clearAnime4kSurface) }
            actions.append(.bindAnime4kSurface(surface))
            usingAnime4K = true
            boundAnime4kSurface = surface
            return actions
        }
        let wasUsingAnime4K = usingAnime4K
        var actions: [VideoOutputRouterAction] = []
        if usingAnime4K {
            if boundAnime4kSurface != nil { actions.append(.clearAnime4kSurface) }
            usingAnime4K = false
            boundAnime4kSurface = nil
        }
        if !directViewAvailable { return actions }
        if wasUsingAnime4K && shouldBindDirect { actions.append(.rebindDirectSurface) }
        return actions
    }
}