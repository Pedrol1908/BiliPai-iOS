import Foundation

/// 上游 profile/AccountPurposeGlassDialog.kt 的 Swift 对照：账号入口玻璃弹层锚点（各入口发布自身触发器快照，不在页面或上一轮触发器上取锚点；不可用回退原生弹层）。
struct ProfileAccountGlassAnchorSpec: Equatable {
    var hasAvailableSource: Bool
    var sourceX: Float
    var sourceY: Float
    var sourceWidth: Float
    var sourceHeight: Float
    var fallsBackToNativePopup: Bool
}

func resolveProfileAccountGlassAnchorSpec(available: Bool, x: Float, y: Float, width: Float, height: Float) -> ProfileAccountGlassAnchorSpec {
    let valid = available && width > 0 && height > 0
    return ProfileAccountGlassAnchorSpec(hasAvailableSource: valid, sourceX: x, sourceY: y, sourceWidth: max(width, 0), sourceHeight: max(height, 0), fallsBackToNativePopup: !valid)
}

func shouldPublishProfileAccountPopupSourceOnClick() -> Bool { true }
func shouldReusePreviousProfileAccountPopupSourceForNextOpen() -> Bool { false }