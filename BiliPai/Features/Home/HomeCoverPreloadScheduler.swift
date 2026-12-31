import Foundation

/// 上游 HomeCoverPreloadScheduler.kt 的 Swift 对照：近/远车道独立推进、窗口变化不取消在途请求与按方向排序的预取索引。
enum HomeCoverPreloadLane: CaseIterable, Equatable { case near, far }

extension HomeCoverPreloadWindow {
    func order(for lane: HomeCoverPreloadLane) -> [Int]? {
        guard let range = lane == .near ? near : far else { return nil }
        let values = Array(range)
        return backward ? Array(values.reversed()) : values
    }
}

func consumeHomeCoverPreloadWindows(windowProvider: @escaping () -> HomeCoverPreloadWindow, needsPreload: @escaping (Int) -> Bool = { _ in true }, preload: @escaping (HomeCoverPreloadLane, Int, @escaping () -> Bool) async -> Void) async {
    await withTaskGroup(of: Void.self) { group in
        for lane in HomeCoverPreloadLane.allCases {
            group.addTask {
                guard let range = windowProvider().order(for: lane) else { return }
                let isCurrent: () -> Bool = { windowProvider().order(for: lane) == range }
                for index in range {
                    if !isCurrent() { break }
                    if !needsPreload(index) { continue }
                    await preload(lane, index, isCurrent)
                }
            }
        }
        await group.waitForAll()
    }
}