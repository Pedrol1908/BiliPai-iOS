import Foundation

/// 上游 HomePagerPageWork.kt 的 Swift 对照：首页 Pager 页面可见/收集更新/执行附加工作的权限。
struct HomePagerPageWork: Equatable {
    let visible: Bool
    let collectUpdates: Bool
    let runActiveWork: Bool
}

enum HomePagerPageWorkPolicy {
    static func resolveHomePagerPageWork(visible: Bool, currentPage: Bool, pagerScrolling: Bool, updatesAllowed: Bool, workAllowed: Bool, visualWorkActive: Bool, unobscured: Bool) -> HomePagerPageWork {
        let exposed = visible && visualWorkActive && unobscured
        return HomePagerPageWork(visible: visible, collectUpdates: visible && updatesAllowed, runActiveWork: exposed && updatesAllowed && currentPage && !pagerScrolling && workAllowed)
    }
}