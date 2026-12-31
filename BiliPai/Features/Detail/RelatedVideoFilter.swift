import Foundation

/// 上游 video/viewmodel/RelatedVideoFilter.kt 的 Swift 对照：保留推荐接口的尺寸信息与条目身份，同时复用视频过滤规则及过滤后的顺序。
struct RelatedVideoIdentity: Equatable, Hashable {
    let aid: Int64
    let bvid: String
}

func filterRelatedVideoCandidates<T>(items: [T], identity: (T) -> RelatedVideoIdentity, filter: ([T]) -> [T]) -> [T] {
    var originals: [RelatedVideoIdentity: T] = [:]
    for item in items { originals[identity(item)] = item }
    return filter(items).compactMap { originals[identity($0)] }
}