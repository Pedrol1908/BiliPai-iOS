import Foundation

/// 上游 HomeFeedRequestCoordinator.kt 的 Swift 对照：主线程首页请求所有权、同目标串行与取消清理协调。
struct HomeFeedRequestTarget: Hashable {
    let category: HomeCategory
    let popularSubCategory: PopularSubCategory?

    static func == (lhs: HomeFeedRequestTarget, rhs: HomeFeedRequestTarget) -> Bool {
        lhs.category.rawValue == rhs.category.rawValue && lhs.popularSubCategory?.rawValue == rhs.popularSubCategory?.rawValue
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(category.rawValue)
        hasher.combine(popularSubCategory?.rawValue)
    }
}

func homeFeedRequestTarget(category: HomeCategory, subCategory: PopularSubCategory) -> HomeFeedRequestTarget {
    HomeFeedRequestTarget(category: category, popularSubCategory: category == .popular ? subCategory : nil)
}

enum HomeFeedRequestKind: Equatable { case initial, refresh, append }

@MainActor
final class HomeFeedRequestCoordinator {
    private final class Request {
        let kind: HomeFeedRequestKind
        var task: Task<Void, Never>?
        init(kind: HomeFeedRequestKind) { self.kind = kind }
    }

    private var ownership: [HomeFeedRequestTarget: NSLock] = [:]
    private var active: [HomeFeedRequestTarget: Request] = [:]
    private var initial: Request? = nil
    private var interaction: Request? = nil

    func start(target: HomeFeedRequestTarget, kind: HomeFeedRequestKind, launchRequest: @escaping (@escaping () async -> Void) -> Task<Void, Never>, load: @escaping () async -> Void) -> Bool {
        if kind == .initial {
            cancelInitial()
            if let existing = active[target], existing.kind != .initial { return false }
        } else {
            if interaction != nil { return false }
            let previous = active[target]
            if previous != nil && kind == .append { return false }
            previous?.task?.cancel()
        }
        let request = Request(kind: kind)
        let mutex = ownership[target] ?? NSLock()
        ownership[target] = mutex
        active[target] = request
        if kind == .initial { initial = request } else { interaction = request }
        let task = launchRequest {
            mutex.lock()
            defer { mutex.unlock() }
            await load()
        }
        request.task = task
        Task { [weak self] in
            await task.value
            self?.finish(request, target: target)
        }
        return true
    }

    private func finish(_ request: Request, target: HomeFeedRequestTarget) {
        if active[target] === request { active.removeValue(forKey: target) }
        if initial === request { initial = nil }
        if interaction === request { interaction = nil }
    }

    func cancelInitial() {
        initial?.task?.cancel()
        initial = nil
    }

    func cancelAndJoin(target: HomeFeedRequestTarget) async {
        if let task = active[target]?.task {
            task.cancel()
            await task.value
        }
    }

    /// 恢复已持久化列表前，等待启动请求的取消清理完成，避免 finally 覆盖新列表。
    func cancelAndJoinForMemoryRecovery() async {
        var tasks: [Task<Void, Never>] = []
        for request in active.values { if let task = request.task, !tasks.contains(where: { $0 == task }) { tasks.append(task) } }
        for task in tasks { task.cancel() }
        for task in tasks { await task.value }
        for mutex in ownership.values { mutex.lock(); mutex.unlock() }
    }
}