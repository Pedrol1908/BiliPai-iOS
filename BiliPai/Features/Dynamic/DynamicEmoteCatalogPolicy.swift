import Foundation

/// 上游 dynamic/components/DynamicEmoteCatalog.kt 的 Swift 对照：动态表情目录（按账号会话缓存 短码→图片 URL、先 business=dynamic 再合并 reply、互斥加载与失败重试间隔）。
struct DynamicEmoteCatalogState: Equatable {
    var cached: [String: String] = [:]
    var cachedPackages: [String] = []
    var loadedSessionKey: String? = nil
    var fullyLoaded: Bool = false
    var lastAttemptMs: Int64 = 0
}

func dynamicEmoteCatalogSnapshot(_ state: DynamicEmoteCatalogState, currentSessionKey: String) -> [String: String] {
    state.loadedSessionKey == currentSessionKey ? state.cached : [:]
}

func shouldLoadDynamicEmoteCatalog(_ state: DynamicEmoteCatalogState, currentSessionKey: String, nowMs: Int64, retryIntervalMs: Int64 = 30000) -> Bool {
    if state.fullyLoaded && state.loadedSessionKey == currentSessionKey { return false }
    return nowMs - state.lastAttemptMs >= max(retryIntervalMs, 0)
}

func mergeDynamicEmoteCatalogs(primary: [String: String], secondary: [String: String]) -> [String: String] {
    var merged = secondary
    for (key, value) in primary { merged[key] = value }
    return merged
}

func shouldInvalidateDynamicEmoteCatalogOnClear() -> Bool { true }