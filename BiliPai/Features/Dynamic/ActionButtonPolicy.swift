import Foundation

/// 上游 dynamic/components/ActionButton.kt 的 Swift 对照：动态操作按钮（点赞/投币/收藏/分享图标与激活态、万级计数格式化、弹性按压与触感）。
struct DynamicActionButtonSpec: Equatable {
    var action: String
    var iconName: String
    var active: Bool
    var countText: String?
    var usesFilledIconWhenActive: Bool = true
    var usesAnimatedCounter: Bool = true
    var usesElasticPress: Bool = true
}

func formatDynamicActionCount(_ count: Int) -> String? {
    if count <= 0 { return nil }
    if count >= 10000 { return String(format: "%.1f万", Double(count) / 10000).replacingOccurrences(of: ".0万", with: "万") }
    return "\(count)"
}

func resolveDynamicActionButtonSpec(action: String, active: Bool, count: Int) -> DynamicActionButtonSpec {
    let base: String
    switch action {
    case "like": base = "thumb_up"
    case "coin": base = "monetization_on"
    case "favorite": base = "star"
    case "share": base = "ios_share"
    default: base = "more_horiz"
    }
    let icon = active && action != "share" ? "\(base)_filled" : base
    return DynamicActionButtonSpec(action: action, iconName: icon, active: active, countText: formatDynamicActionCount(count))
}

func shouldAnimateDynamicActionCounter(oldCount: Int, newCount: Int) -> Bool { oldCount != newCount }