import Foundation

/// 上游 LiveBrowseRequestPolicy.kt 的 Swift 对照：直播列表请求所有权与分页推进。
final class LiveBrowseRequestPolicy {
    final class Request {
        let page: Int
        let append: Bool
        init(page: Int, append: Bool) { self.page = page; self.append = append }
    }

    private var active: Request?
    private var nextPage = 1

    func refresh(replace: Bool = false) -> Request? {
        if !replace && active?.append == false { return nil }
        let request = Request(page: 1, append: false)
        active = request
        return request
    }

    func loadMore(hasMore: Bool) -> Request? {
        if active != nil || !hasMore { return nil }
        let request = Request(page: nextPage, append: true)
        active = request
        return request
    }

    func owns(_ request: Request) -> Bool { active === request }

    func succeed(_ request: Request, followingPage: Int? = nil) -> Bool {
        guard owns(request) else { return false }
        nextPage = followingPage ?? (request.page + 1)
        active = nil
        return true
    }

    func fail(_ request: Request) -> Bool {
        guard owns(request) else { return false }
        active = nil
        return true
    }

    func invalidate() {
        active = nil
        nextPage = 1
    }
}
