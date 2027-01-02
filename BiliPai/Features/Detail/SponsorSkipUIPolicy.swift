import Foundation

/// 上游 video/ui/components/SponsorSkipUI.kt 的 Swift 对照：空降助手跳过 UI（动作类型中文标签 SKIP/MUTE/FULL/POI 与撤销条/静音条/跳过提示可见性）。
func sponsorActionTypeLabel(_ actionType: String) -> String {
    switch actionType {
    case "SKIP": return "跳过"
    case "MUTE": return "静音"
    case "FULL": return "整段标记"
    case "POI": return "定位"
    default: return actionType
    }
}

struct SponsorSkipBannerSpec: Equatable {
    var showsUndoSkipBanner: Bool
    var showsMuteBanner: Bool
    var canDownvote: Bool
    var canDismiss: Bool
}

func resolveSponsorSkipBannerSpec(hasUndoState: Bool, visible: Bool, hasMuteSegment: Bool, isFullscreen: Bool) -> SponsorSkipBannerSpec {
    SponsorSkipBannerSpec(showsUndoSkipBanner: hasUndoState && visible, showsMuteBanner: hasMuteSegment && visible, canDownvote: hasUndoState && visible && !isFullscreen || (hasUndoState && visible), canDismiss: visible)
}