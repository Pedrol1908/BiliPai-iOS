import Foundation

/// 上游 profile/ProfilePageLoadEffect.kt 的 Swift 对照：账号会话刷新世代只在活跃页消费一次；上次已处理世代跨重挂载保留，失活期间新世代在再次活跃时补处理。
struct ProfilePageLoadEffectState: Equatable {
    private(set) var handledGeneration: Int = 0

    mutating func onBecameActive(isActive: Bool, currentGeneration: Int) -> (shouldLoad: Bool, force: Bool) {
        if !isActive { return (false, false) }
        let force = currentGeneration > handledGeneration
        if force { handledGeneration = currentGeneration }
        return (true, force)
    }

    mutating func resetHandledGeneration() { handledGeneration = 0 }
}

func shouldForceProfileLoadForAccountSessionRefresh(isCurrentPage: Bool, accountSessionRefreshGeneration: Int, handledAccountSessionRefreshGeneration: Int) -> Bool {
    isCurrentPage && accountSessionRefreshGeneration > handledAccountSessionRefreshGeneration
}

func resolveProfilePageLoadForce(isActive: Bool, currentGeneration: Int, handledGeneration: Int) -> Bool {
    isActive && currentGeneration > handledGeneration
}