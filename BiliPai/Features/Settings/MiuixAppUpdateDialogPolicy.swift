import Foundation

/// 上游 settings/update/MiuixAppUpdateDialog.kt 的 Swift 对照：Miuix 更新弹窗兼容入口（统一收口到 Material3 弹窗；按当前主题与弹窗玻璃开关分派 Miuix/玻璃/MD3）。
struct MiuixAppUpdateDialogSpec: Equatable {
    var unifiedIntoMaterial3Dialog: Bool = true
    var dispatchSurface: String
    var usesCustomContentScrollState: Bool = true
    var showsProgress: Bool
    var canDismiss: Bool
}

func resolveMiuixAppUpdateDialogSpec(uiStyle: String, popupGlassEnabled: Bool, isDownloading: Bool) -> MiuixAppUpdateDialogSpec {
    let surface: String
    if popupGlassEnabled { surface = "GLASS" }
    else if uiStyle == "MIUIX" { surface = "MIUIX_WINDOW_DIALOG" }
    else { surface = "MATERIAL3" }
    return MiuixAppUpdateDialogSpec(dispatchSurface: surface, showsProgress: isDownloading, canDismiss: !isDownloading)
}

func shouldRouteUpdateDialogThroughAppAlertDialog() -> Bool { true }