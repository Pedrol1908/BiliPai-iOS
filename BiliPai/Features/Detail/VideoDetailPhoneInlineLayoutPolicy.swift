import Foundation

/// 上游 video/screen/VideoDetailPhoneInlineLayout.kt 的 Swift 对照：手机详情内联布局（非平板分栏且无物理遮挡铰链时全屏/PiP 共用同父播放器宿主，三个槽位 phone_detail_player/backdrop/body）。
let PHONE_DETAIL_PLAYER_SLOT = "phone_detail_player"
let PHONE_DETAIL_BACKDROP_SLOT = "phone_detail_backdrop"
let PHONE_DETAIL_BODY_SLOT = "phone_detail_body"

func shouldHostPhoneFullscreenInSameParentSpec(retainedInlineUseTabletLayout: Bool, fullscreenOccludingHingePresent: Bool) -> Bool {
    !retainedInlineUseTabletLayout && !fullscreenOccludingHingePresent
}

func shouldMeasurePhoneDetailBodySpec(suspendBody: Bool, isFullscreenInSameParent: Bool) -> Bool {
    !suspendBody && !isFullscreenInSameParent
}