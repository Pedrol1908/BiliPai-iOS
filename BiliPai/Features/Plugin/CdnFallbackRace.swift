import Foundation

/// 上游 CdnFallbackRace.kt 的 Swift 对照：并发探测候选 CDN，首个通过校验的候选胜出并取消其余。
enum CdnFallbackRace {
    private enum RaceResult<Candidate> { case candidate(Candidate), failed, timeout }

    static func firstVerifiedCdn<Candidate: Sendable>(candidates: [Candidate], timeoutMs: UInt64, verify: @escaping @Sendable (Candidate) async -> Bool) async -> Candidate? {
        await withTaskGroup(of: RaceResult<Candidate>.self) { group in
            group.addTask {
                try? await Task.sleep(nanoseconds: timeoutMs * 1_000_000)
                return .timeout
            }
            for candidate in candidates {
                group.addTask {
                    let ok = await verify(candidate)
                    return ok ? .candidate(candidate) : .failed
                }
            }
            while let result = await group.next() {
                switch result {
                case .candidate(let candidate):
                    group.cancelAll()
                    return candidate
                case .timeout:
                    group.cancelAll()
                    return nil
                case .failed:
                    continue
                }
            }
            return nil
        }
    }
}