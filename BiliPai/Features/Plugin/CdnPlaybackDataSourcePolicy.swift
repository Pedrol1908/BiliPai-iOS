import Foundation

/// 上游 plugin/CdnPlaybackDataSource.kt 的 Swift 对照：CDN 播放数据源（有限 Range 与增强模式可探测开区间走并行多节点调度、失败回退上游、Akamai 无界读拒绝时退化为顺序有限 Range、后台/蜂窝/WiFi 门控与并行升级封锁标记）。
struct BoundedCdnRangeFailureSpec: Error, Equatable { var status: Int? }

struct CdnPlaybackDataSourceSpec: Equatable {
    var useParallelScheduler: Bool
    var allowOpenEndedProbe: Bool
    var allowSequentialBoundedAkamai: Bool
    var delegateOpen: Bool
    var parallelUpgradeBlocked: Bool
    var fallbackHost: String?
}

func resolveCdnPlaybackDataSourceSpec(isFiniteRange: Bool, enhancedModeActive: Bool, isAkamaiHost: Bool, unboundedReadRejected: Bool, background: Bool, isWifi: Bool, allowCellular: Bool, parallelUpgradeBlocked: Bool) -> CdnPlaybackDataSourceSpec {
    let networkAllowed = !background && (isWifi || allowCellular)
    let parallel = networkAllowed && !parallelUpgradeBlocked && (isFiniteRange || (enhancedModeActive && !unboundedReadRejected))
    let sequentialAkamai = !parallel && isAkamaiHost && unboundedReadRejected && networkAllowed
    return CdnPlaybackDataSourceSpec(useParallelScheduler: parallel, allowOpenEndedProbe: enhancedModeActive && !background, allowSequentialBoundedAkamai: sequentialAkamai, delegateOpen: !parallel && !sequentialAkamai, parallelUpgradeBlocked: parallelUpgradeBlocked, fallbackHost: nil)
}

func shouldFallbackCdnRangeToUpstreamSpec(statusCode: Int?) -> Bool {
    guard let code = statusCode else { return true }
    return code < 200 || code >= 300
}

func shouldBlockCdnParallelUpgradeAfterFailureSpec(failureCount: Int, threshold: Int = 1) -> Bool { failureCount >= threshold }