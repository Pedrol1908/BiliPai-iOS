import Foundation

/// 上游 plugin/CdnMirrorPoolPolicy.kt 的 Swift 对照：CDN 加速模式/并行镜像池/并发预设枚举与存储值解析、线程上限。
let CDN_MIRROR_POOL_MAX_CONNECTIONS = 4
let CDN_MIRROR_POOL_ENHANCED_MAX_CONNECTIONS = 8

enum CdnAccelerationMode: String, CaseIterable, Equatable {
    case off = "off"
    case onDemand = "on_demand"
    case always = "always"

    var label: String { switch self { case .off: return "关闭"; case .onDemand: return "按需"; case .always: return "始终" } }
    var description: String {
        switch self {
        case .off: return "始终使用单连接（支持 HTTP/3），省流量且最稳妥"
        case .onDemand: return "默认单连接；仅在 Wi-Fi 下吞吐不足或缓冲偏低时自动启用 4–6 线程加速，缓冲充足即退回单连接"
        case .always: return "始终按设定线程数与节点池并发拉取，适合海外跨洋或 4K 高码率场景"
        }
    }

    static let defaultMode: CdnAccelerationMode = .onDemand

    static func fromStorageValue(_ value: String?, legacyParallelEnabled: Bool = false) -> CdnAccelerationMode {
        if let matched = CdnAccelerationMode(rawValue: value ?? "") { return matched }
        return legacyParallelEnabled ? .always : .defaultMode
    }
}

enum CdnParallelMirrorMode: String, CaseIterable, Equatable {
    case autoAdaptive = "auto_adaptive"
    case safeSigned = "safe_signed"
    case hybridOverseas = "hybrid_overseas"
    case mainlandUpos = "mainland_upos"
    case overseasUpos = "overseas_upos"
    case customHosts = "custom_hosts"

    var label: String {
        switch self {
        case .autoAdaptive: return "智能匹配"
        case .safeSigned: return "仅签名"
        case .hybridOverseas: return "海外混合"
        case .mainlandUpos: return "大陆节点"
        case .overseasUpos: return "海外节点"
        case .customHosts: return "自定义"
        }
    }

    var description: String {
        switch self {
        case .autoAdaptive: return "按当前网络区域自动匹配：海外使用海外优先+大陆补片混合池，大陆使用安全签名线路"
        case .safeSigned: return "仅使用 B 站当前返回的签名线路，不合成额外镜像"
        case .hybridOverseas: return "首包优先海外与香港边缘节点，回源偏慢时自动拉入大陆 UPOS 并发补片"
        case .mainlandUpos: return "海外观看冷门/4K 视频推荐：从多个大陆官方 UPOS 节点并发拉取，失败自动回退原线路"
        case .overseasUpos: return "优先使用海外与香港官方镜像节点并发拉取"
        case .customHosts: return "仅在手动指定的 B 站官方 CDN 域名间并发拉取"
        }
    }

    static func fromStorageValue(_ value: String?) -> CdnParallelMirrorMode {
        CdnParallelMirrorMode(rawValue: value ?? "") ?? .autoAdaptive
    }
}

enum CdnConcurrencyPreset: String, CaseIterable, Equatable {
    case conservative = "4"
    case auto = "0"
    case threads8 = "8"

    var storageValue: Int { Int(rawValue) ?? 0 }
    var label: String { switch self { case .conservative: return "保守"; case .auto: return "自动"; case .threads8: return "8 线程" } }
    var maxConnections: Int { switch self { case .conservative: return CDN_MIRROR_POOL_MAX_CONNECTIONS; case .auto: return CDN_MIRROR_POOL_ENHANCED_MAX_CONNECTIONS; case .threads8: return 8 } }
    var isAuto: Bool { self == .auto }

    static func fromStorageValue(_ value: Int?) -> CdnConcurrencyPreset {
        guard let value = value else { return .auto }
        if value == 0 { return .auto }
        if value <= CDN_MIRROR_POOL_MAX_CONNECTIONS { return .conservative }
        if value >= 8 { return .threads8 }
        return .auto
    }
}

/// 有效并发连接数：自动模式下取增强上限，关闭加速时退回单连接。
func resolveEffectiveCdnConnections(accelerationMode: CdnAccelerationMode, preset: CdnConcurrencyPreset) -> Int {
    if accelerationMode == .off { return 1 }
    return max(preset.maxConnections, 1)
}

/// 是否在按需模式下启用多线程加速：仅在 Wi-Fi 下、吞吐不足或缓冲偏低且缓冲安全裕量足够时启用。
func shouldEnableAdaptiveCdnAcceleration(accelerationMode: CdnAccelerationMode, isWifi: Bool, throughputBps: Double, lowBuffer: Bool, safeBufferEnough: Bool) -> Bool {
    switch accelerationMode {
    case .off: return false
    case .always: return true
    case .onDemand:
        if !isWifi { return false }
        if safeBufferEnough { return false }
        return lowBuffer || throughputBps < 512 * 1024
    }
}

struct CdnMirrorConfig: Equatable {
    var accelerationMode: CdnAccelerationMode = .onDemand
    var mirrorMode: CdnParallelMirrorMode = .autoAdaptive
    var concurrencyPreset: CdnConcurrencyPreset = .auto
    var customHosts: [String] = []
}

func normalizeCdnMirrorConfig(_ config: CdnMirrorConfig) -> CdnMirrorConfig {
    var result = config
    let hosts = config.customHosts.map { $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }.filter { !$0.isEmpty }
    result.customHosts = Array(Set(hosts)).sorted()
    if result.mirrorMode == .customHosts && result.customHosts.isEmpty { result.mirrorMode = .safeSigned }
    return result
}