import Foundation

/// 上游 settings/DonationDialogContainer.kt 的 Swift 对照：赞赏弹窗容器（按锚点缩放平移、圆角与裁切、弹出层表面类型、指针拦截与输入消费）。
struct DonationDialogContainerSpec: Equatable {
    var visible: Bool
    var anchorOriginX: Float
    var anchorOriginY: Float
    var scale: Float
    var cornerRadiusDp: Float = 24
    var clipsToBounds: Bool = true
    var consumesOutsidePointers: Bool = true
    var surfaceType: String
}

func resolveDonationDialogContainerSpec(visible: Bool, anchorX: Float, anchorY: Float, anchorWidth: Float, anchorHeight: Float, uiStyle: String) -> DonationDialogContainerSpec {
    let validAnchor = anchorWidth > 0 && anchorHeight > 0
    return DonationDialogContainerSpec(visible: visible, anchorOriginX: max(anchorX, 0), anchorOriginY: max(anchorY, 0), scale: validAnchor ? 1 : 0.92, surfaceType: uiStyle == "MIUIX" ? "MIUIX" : "MATERIAL3")
}

func shouldDismissDonationDialogOnOutsidePointer() -> Bool { true }