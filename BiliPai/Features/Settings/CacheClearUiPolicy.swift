import Foundation

/// 上游 settings/CacheClearUiPolicy.kt 的 Swift 对照：缓存清理选项、预设目标集合、自动清理状态摘要、清理前后对比与确认文案。
enum CacheClearTarget: String, CaseIterable, Equatable {
    case playbackQuality = "PLAYBACK_QUALITY"
    case network = "NETWORK"
    case imagePreview = "IMAGE_PREVIEW"
    case subtitleDanmaku = "SUBTITLE_DANMAKU"
    case tempFilesAndLogs = "TEMP_FILES_AND_LOGS"
    case appMetadata = "APP_METADATA"
}

struct CacheClearOptionUiModel: Equatable {
    var target: CacheClearTarget
    var title: String
    var description: String
    var defaultSelected: Bool
}

func resolveCacheClearOptions() -> [CacheClearOptionUiModel] {
    [
        CacheClearOptionUiModel(target: .playbackQuality, title: "播放地址与画质协商缓存", description: "修复切画质后旧流复用、协商失败或冷却状态残留", defaultSelected: true),
        CacheClearOptionUiModel(target: .network, title: "网络缓存", description: "清除旧接口响应与 HTTP 缓存，避免返回过期播放信息", defaultSelected: true),
        CacheClearOptionUiModel(target: .imagePreview, title: "图片与预览图缓存", description: "清除图片、封面和进度条预览图，下次会重新下载", defaultSelected: false),
        CacheClearOptionUiModel(target: .subtitleDanmaku, title: "字幕与弹幕缓存", description: "重新拉取字幕 cue 和弹幕数据，排查时间轴异常", defaultSelected: true),
        CacheClearOptionUiModel(target: .tempFilesAndLogs, title: "临时文件与日志", description: "释放内部临时文件、外部缓存和诊断日志占用", defaultSelected: false),
        CacheClearOptionUiModel(target: .appMetadata, title: "关注与签名元数据缓存", description: "清除 Following/WBI 等可重建元数据缓存", defaultSelected: false)
    ]
}

func resolveDefaultCacheClearTargets() -> Set<CacheClearTarget> {
    Set(resolveCacheClearOptions().filter { $0.defaultSelected }.map { $0.target })
}

enum CacheClearPreset: String, CaseIterable, Equatable {
    case recommended = "RECOMMENDED"
    case spaceSaving = "SPACE_SAVING"
    case all = "ALL"
}

enum CacheClearDialogStage: String, Equatable {
    case select = "SELECT"
    case clearing = "CLEARING"
    case complete = "COMPLETE"
    case error = "ERROR"
}

private let spaceSavingCacheTargets: Set<CacheClearTarget> = [.network, .imagePreview, .tempFilesAndLogs]

func resolvePresetTargets(_ preset: CacheClearPreset) -> Set<CacheClearTarget> {
    switch preset {
    case .recommended: return resolveDefaultCacheClearTargets()
    case .spaceSaving: return spaceSavingCacheTargets
    case .all: return Set(CacheClearTarget.allCases)
    }
}

func resolveCacheClearPreset(selectedTargets: Set<CacheClearTarget>) -> CacheClearPreset? {
    if selectedTargets == resolveDefaultCacheClearTargets() { return .recommended }
    if selectedTargets == spaceSavingCacheTargets { return .spaceSaving }
    if selectedTargets == Set(CacheClearTarget.allCases) { return .all }
    return nil
}

enum AutoCacheClearInterval: String, Equatable {
    case never = "NEVER"
    case daily = "DAILY"
    case weekly = "WEEKLY"
    case monthly = "MONTHLY"
    case always = "ALWAYS"

    var label: String {
        switch self {
        case .never: return "关闭"
        case .daily: return "每天"
        case .weekly: return "每周"
        case .monthly: return "每月"
        case .always: return "每次退出"
        }
    }
}

func formatCacheClearPercent(_ value: Int64, _ thresholdBytes: Int64) -> String {
    if thresholdBytes <= 0 { return "0%" }
    let percent = min(max(Double(value) / Double(thresholdBytes) * 100, 0), 999)
    return String(format: "%.1f%%", percent)
}

func formatCacheClearBytes(_ bytes: Int64) -> String {
    let value = Double(max(bytes, 0))
    if value >= 1024 * 1024 * 1024 { return String(format: "%.2f GB", value / (1024 * 1024 * 1024)) }
    if value >= 1024 * 1024 { return String(format: "%.1f MB", value / (1024 * 1024)) }
    if value >= 1024 { return String(format: "%.1f KB", value / 1024) }
    return "\(Int64(value)) B"
}

func resolveAutoCacheClearStatusSummary(interval: AutoCacheClearInterval, thresholdGb: Int, reclaimableDiskBytes: Int64?, lastAutoClearAtMillis: Int64, nowMillis: Int64 = Int64(Date().timeIntervalSince1970 * 1000)) -> String {
    var parts: [String] = []
    parts.append(interval == .never ? "自动清理未开启" : "自动清理：\(interval.label)")
    let safeThresholdGb = max(thresholdGb, 1)
    let thresholdBytes = Int64(safeThresholdGb) * 1024 * 1024 * 1024
    if let reclaimable = reclaimableDiskBytes {
        let percentText = formatCacheClearPercent(max(reclaimable, 0), thresholdBytes)
        parts.append("上限 \(safeThresholdGb) GB（当前 \(percentText)）")
    } else {
        parts.append("上限 \(safeThresholdGb) GB")
    }
    if lastAutoClearAtMillis > 0 && nowMillis >= lastAutoClearAtMillis {
        let elapsed = nowMillis - lastAutoClearAtMillis
        let hourMillis: Int64 = 3_600_000
        let dayMillis: Int64 = 24 * hourMillis
        if elapsed < hourMillis { parts.append("刚刚自动清理") }
        else if elapsed < dayMillis { parts.append("\(elapsed / hourMillis) 小时前自动清理") }
        else { parts.append("\(elapsed / dayMillis) 天前自动清理") }
    }
    return parts.joined(separator: " · ")
}

func resolveCacheClearDeltaSummary(beforeDiskBytes: Int64?, afterDiskBytes: Int64?) -> String? {
    guard let before = beforeDiskBytes, let after = afterDiskBytes else { return nil }
    return "\(formatCacheClearBytes(max(before, 0))) → \(formatCacheClearBytes(max(after, 0)))"
}

func resolveCacheClearConfirmationMessage(selectedTargets: Set<CacheClearTarget> = resolveDefaultCacheClearTargets()) -> String {
    if selectedTargets.isEmpty { return "未选择任何要清理的缓存" }
    let names = resolveCacheClearOptions().filter { selectedTargets.contains($0.target) }.map { $0.title }
    return "将清理 \(selectedTargets.count) 项缓存：\(names.joined(separator: "、"))。清理后部分内容需要重新加载，收藏、历史和登录状态不受影响。"
}