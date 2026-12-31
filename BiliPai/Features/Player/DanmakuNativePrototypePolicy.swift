import Foundation

/// 上游 DanmakuNativePrototypePolicy.kt 的 Swift 对照：连续 3 次性能采样超阈值才启用原生弹幕渲染实验。
struct DanmakuRenderPerformanceSample: Equatable {
    let frameP95Ms: Double
    let danmakuDrawCpuShare: Double
}

enum DanmakuNativePrototypePolicy {
    static let requiredGateBreaches = 3
    static let nativeGateFrameP95Ms = 16.7
    static let nativeGateDrawCPUShare = 0.40

    static func shouldPrototypeNativeDanmakuRenderer(recentSamples: [DanmakuRenderPerformanceSample]) -> Bool {
        let last = Array(recentSamples.suffix(requiredGateBreaches))
        guard last.count == requiredGateBreaches else { return false }
        return last.allSatisfy { $0.frameP95Ms > nativeGateFrameP95Ms && $0.danmakuDrawCpuShare > nativeGateDrawCPUShare }
    }
}