import Foundation

/// 上游 plugin/CdnTransferControls.kt 的 Swift 对照：CDN 传输插件宿主控制（并行下载开关/加速模式/镜像池/并发/蜂窝网络许可）。
struct CdnParallelConfig: Equatable {
    var parallelDownloadEnabled: Bool = false
    var accelerationMode: CdnAccelerationMode = .off
    var mirrorMode: CdnParallelMirrorMode = .autoAdaptive
    var concurrencyPreset: CdnConcurrencyPreset = .auto
    var allowCellular: Bool = false
}

struct CdnTransferControlsState: Equatable {
    var config: CdnParallelConfig = CdnParallelConfig()

    func canUseParallelDownload() -> Bool { true }

    mutating func setParallelDownloadEnabled(_ enabled: Bool) {
        config.parallelDownloadEnabled = enabled
        if !enabled { config.accelerationMode = .off }
        else if config.accelerationMode == .off { config.accelerationMode = .onDemand }
    }

    /// 加速模式 OFF 等价于关闭并行；其余模式等价于开启并行。
    mutating func setAccelerationMode(_ mode: CdnAccelerationMode) {
        setParallelDownloadEnabled(mode != .off)
        config.accelerationMode = mode
    }

    mutating func setParallelMirrorMode(_ mode: CdnParallelMirrorMode) { config.mirrorMode = mode }
    mutating func setParallelConcurrencyPreset(_ preset: CdnConcurrencyPreset) { config.concurrencyPreset = preset }
    mutating func setParallelAllowCellular(_ allow: Bool) { config.allowCellular = allow }
}