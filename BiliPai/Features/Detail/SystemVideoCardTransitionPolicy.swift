import Foundation

/// 上游 video/SystemVideoCardTransition.kt 的 Swift 对照：系统卡片转场能力（STANDARD 不可用、可配置模糊、返回动画元数据可空、OPlus 窗口门面与系统窗口判定）。
let SYSTEM_VIDEO_CARD_EXTRA_SESSION = "official_video_card_session"

struct SystemVideoCardCapabilitySpec: Equatable {
    var method: String = "STANDARD"
    var configurableBlur: Bool = false
    var backAnimMetadata: String?
    var oplusSdkWindow: Bool = false
    var systemConditionSummary: String?
    var officialSupport: Int?

    var available: Bool { method != "STANDARD" }
    var usesSystemWindow: Bool { method != "STANDARD" && method != "ANDROID_SHARED" }
}

func resolveSystemVideoCardCapabilitySpec(method: String, configurableBlur: Bool, backAnimMetadata: String?, oplusSdkWindow: Bool, systemConditionSummary: String?, officialSupport: Int?) -> SystemVideoCardCapabilitySpec {
    let validMethods: Set<String> = ["STANDARD", "ANDROID_SHARED", "OFFICIAL_SDK", "OPLUS_SDK"]
    let resolvedMethod = validMethods.contains(method) ? method : "STANDARD"
    let meta = backAnimMetadata?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return SystemVideoCardCapabilitySpec(method: resolvedMethod, configurableBlur: configurableBlur, backAnimMetadata: meta.isEmpty ? nil : meta, oplusSdkWindow: oplusSdkWindow, systemConditionSummary: systemConditionSummary, officialSupport: officialSupport)
}