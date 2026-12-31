import Foundation

/// 上游 RelatedVideoPublicationGate.kt 的 Swift 对照：相关推荐等待主加载/发布许可并校验请求仍为当前代次。
func awaitRelatedVideoRequest(primaryLoad: Task<Void, Never>?, requestIsCurrent: @escaping () -> Bool) async -> Bool {
    if let primaryLoad { await primaryLoad.value }
    return requestIsCurrent()
}

func awaitRelatedVideoPublication(waitUntilAllowed: @escaping () async -> Void, requestIsCurrent: @escaping () -> Bool) async -> Bool {
    await waitUntilAllowed()
    return requestIsCurrent()
}