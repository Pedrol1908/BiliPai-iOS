import Foundation

/// 上游 WeakNetworkPromptLearningPolicy.kt 的 Swift 对照：弱网降画质提示的灵敏度档位、冷却、Wi-Fi/移动网络分别学习与设置副标题。
let WEAK_NETWORK_STRICTNESS_MIN = -2
let WEAK_NETWORK_STRICTNESS_MAX = 6
let WEAK_NETWORK_MANUAL_DOWNGRADE_WINDOW_MS: Int64 = 20_000
let WEAK_NETWORK_MIN_EFFECTIVE_STALL_MS: Int64 = 1_200
let WEAK_NETWORK_SINGLE_STALL_MS: Int64 = 7_500
let WEAK_NETWORK_REBUFFER_WINDOW_MS: Int64 = 45_000
let WEAK_NETWORK_REBUFFER_COUNT_THRESHOLD = 3
let WEAK_NETWORK_REBUFFER_MIN_TOTAL_DURATION_MS: Int64 = 4_500

enum WeakNetworkBucket: Equatable { case wifi, cellular }
enum WeakNetworkPromptOutcome: Equatable { case accepted, manualDowngradeDuringStall, dismissed, autoDismissedIgnored }

struct WeakNetworkLearningState: Equatable {
    var strictnessScore: Int = 0
    var consecutiveNegativeCount: Int = 0
    var acceptedCount: Int = 0
    var dismissedCount: Int = 0
    var ignoredCount: Int = 0
    var cooldownUntilEpochMs: Int64 = 0

    var totalFeedbackCount: Int { acceptedCount + dismissedCount + ignoredCount }
}

struct WeakNetworkAdaptiveState: Equatable {
    var wifi: WeakNetworkLearningState = WeakNetworkLearningState()
    var cellular: WeakNetworkLearningState = WeakNetworkLearningState()

    var hasLearnedFeedback: Bool { wifi.totalFeedbackCount > 0 || cellular.totalFeedbackCount > 0 }

    func stateFor(_ bucket: WeakNetworkBucket) -> WeakNetworkLearningState {
        bucket == .wifi ? wifi : cellular
    }

    func recordOutcome(bucket: WeakNetworkBucket, outcome: WeakNetworkPromptOutcome, nowEpochMs: Int64) -> WeakNetworkAdaptiveState {
        var next = self
        if bucket == .wifi { next.wifi = recordWeakNetworkPromptOutcome(state: wifi, outcome: outcome, nowEpochMs: nowEpochMs) }
        else { next.cellular = recordWeakNetworkPromptOutcome(state: cellular, outcome: outcome, nowEpochMs: nowEpochMs) }
        return next
    }
}

struct WeakNetworkPromptProfile: Equatable {
    let minEffectiveStallMs: Int64
    let singleStallThresholdMs: Int64
    let rebufferWindowMs: Int64
    let rebufferCountThreshold: Int
    let rebufferMinTotalDurationMs: Int64
    let summaryLabel: String
}

func resolveWeakNetworkPromptProfile(state: WeakNetworkLearningState) -> WeakNetworkPromptProfile {
    let clamped = min(max(state.strictnessScore, WEAK_NETWORK_STRICTNESS_MIN), WEAK_NETWORK_STRICTNESS_MAX)
    if clamped <= -2 {
        return WeakNetworkPromptProfile(minEffectiveStallMs: 1_000, singleStallThresholdMs: 5_500, rebufferWindowMs: 45_000, rebufferCountThreshold: 2, rebufferMinTotalDurationMs: 3_200, summaryLabel: "更灵敏")
    }
    if clamped == -1 {
        return WeakNetworkPromptProfile(minEffectiveStallMs: 1_100, singleStallThresholdMs: 6_500, rebufferWindowMs: 45_000, rebufferCountThreshold: 3, rebufferMinTotalDurationMs: 3_800, summaryLabel: "略灵敏")
    }
    if clamped == 0 {
        return WeakNetworkPromptProfile(minEffectiveStallMs: WEAK_NETWORK_MIN_EFFECTIVE_STALL_MS, singleStallThresholdMs: WEAK_NETWORK_SINGLE_STALL_MS, rebufferWindowMs: WEAK_NETWORK_REBUFFER_WINDOW_MS, rebufferCountThreshold: WEAK_NETWORK_REBUFFER_COUNT_THRESHOLD, rebufferMinTotalDurationMs: WEAK_NETWORK_REBUFFER_MIN_TOTAL_DURATION_MS, summaryLabel: "标准")
    }
    if clamped <= 2 {
        return WeakNetworkPromptProfile(minEffectiveStallMs: 1_500, singleStallThresholdMs: 9_500, rebufferWindowMs: 45_000, rebufferCountThreshold: 3, rebufferMinTotalDurationMs: 6_000, summaryLabel: "偏克制")
    }
    if clamped <= 4 {
        return WeakNetworkPromptProfile(minEffectiveStallMs: 1_800, singleStallThresholdMs: 12_000, rebufferWindowMs: 50_000, rebufferCountThreshold: 4, rebufferMinTotalDurationMs: 8_000, summaryLabel: "较克制")
    }
    return WeakNetworkPromptProfile(minEffectiveStallMs: 2_200, singleStallThresholdMs: 15_000, rebufferWindowMs: 60_000, rebufferCountThreshold: 5, rebufferMinTotalDurationMs: 11_000, summaryLabel: "极少打扰")
}

func isWeakNetworkPromptInCooldown(state: WeakNetworkLearningState, nowEpochMs: Int64) -> Bool {
    state.cooldownUntilEpochMs > nowEpochMs
}

func recordWeakNetworkPromptOutcome(state: WeakNetworkLearningState, outcome: WeakNetworkPromptOutcome, nowEpochMs: Int64) -> WeakNetworkLearningState {
    switch outcome {
    case .accepted:
        var next = state
        next.strictnessScore = min(max(state.strictnessScore - 2, WEAK_NETWORK_STRICTNESS_MIN), WEAK_NETWORK_STRICTNESS_MAX)
        next.consecutiveNegativeCount = 0
        next.acceptedCount = state.acceptedCount + 1
        next.cooldownUntilEpochMs = 0
        return next
    case .manualDowngradeDuringStall:
        var next = state
        next.strictnessScore = min(max(state.strictnessScore - 1, WEAK_NETWORK_STRICTNESS_MIN), WEAK_NETWORK_STRICTNESS_MAX)
        next.consecutiveNegativeCount = 0
        next.acceptedCount = state.acceptedCount + 1
        next.cooldownUntilEpochMs = 0
        return next
    case .dismissed:
        let nextNegative = min(state.consecutiveNegativeCount + 1, 5)
        let cooldownMs: Int64
        switch nextNegative { case 1: cooldownMs = 10 * 60_000; case 2: cooldownMs = 30 * 60_000; case 3: cooldownMs = 60 * 60_000; default: cooldownMs = 120 * 60_000 }
        var next = state
        next.strictnessScore = min(max(state.strictnessScore + 2, WEAK_NETWORK_STRICTNESS_MIN), WEAK_NETWORK_STRICTNESS_MAX)
        next.consecutiveNegativeCount = nextNegative
        next.dismissedCount = state.dismissedCount + 1
        next.cooldownUntilEpochMs = nowEpochMs + cooldownMs
        return next
    case .autoDismissedIgnored:
        let nextNegative = min(state.consecutiveNegativeCount + 1, 5)
        let cooldownMs: Int64
        switch nextNegative { case 1: cooldownMs = 5 * 60_000; case 2: cooldownMs = 15 * 60_000; case 3: cooldownMs = 30 * 60_000; default: cooldownMs = 60 * 60_000 }
        var next = state
        next.strictnessScore = min(max(state.strictnessScore + 1, WEAK_NETWORK_STRICTNESS_MIN), WEAK_NETWORK_STRICTNESS_MAX)
        next.consecutiveNegativeCount = nextNegative
        next.ignoredCount = state.ignoredCount + 1
        next.cooldownUntilEpochMs = nowEpochMs + cooldownMs
        return next
    }
}

func resolveWeakNetworkDegradeSettingSubtitle(enabled: Bool, state: WeakNetworkLearningState) -> String {
    if !enabled { return "已关闭，播放卡顿时不再弹出降画质提示" }
    if state.totalFeedbackCount <= 0 { return "连续卡顿或长时间缓冲时提示切换画质，并根据你的操作自动调整灵敏度" }
    let profile = resolveWeakNetworkPromptProfile(state: state)
    return "连续卡顿或长时间缓冲时提示切换画质；当前习惯：\(profile.summaryLabel)"
}

func resolveWeakNetworkDegradeSettingSubtitle(enabled: Bool, state: WeakNetworkAdaptiveState) -> String {
    if !enabled { return "已关闭，播放卡顿时不再弹出降画质提示" }
    if !state.hasLearnedFeedback { return "连续卡顿或长时间缓冲时提示切换画质，并按 Wi-Fi 与移动网络分别学习灵敏度" }
    var parts: [String] = []
    if state.wifi.totalFeedbackCount > 0 { parts.append("Wi-Fi：" + resolveWeakNetworkPromptProfile(state: state.wifi).summaryLabel) }
    if state.cellular.totalFeedbackCount > 0 { parts.append("移动网络：" + resolveWeakNetworkPromptProfile(state: state.cellular).summaryLabel) }
    return "连续卡顿或长时间缓冲时提示切换画质；" + parts.joined(separator: " · ")
}