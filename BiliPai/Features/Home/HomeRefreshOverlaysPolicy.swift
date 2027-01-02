import Foundation

/// 上游 home/HomeRefreshOverlays.kt 的 Swift 对照：首页刷新浮层（刷新中提示条、横向拖动关闭、层级 zIndex 与自动隐藏）。
struct HomeRefreshOverlaysSpec: Equatable {
    var showsRefreshingBanner: Bool
    var showsErrorBanner: Bool
    var bannerMessage: String?
    var dismissibleByDrag: Bool = true
    var autoHideMillis: Int64 = 2500
    var zIndex: Float = 2
}

func resolveHomeRefreshOverlaysSpec(isRefreshing: Bool, errorMessage: String?, itemCount: Int) -> HomeRefreshOverlaysSpec {
    let trimmed = errorMessage?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let hasError = !trimmed.isEmpty
    return HomeRefreshOverlaysSpec(showsRefreshingBanner: isRefreshing, showsErrorBanner: hasError, bannerMessage: isRefreshing ? "正在刷新" : (hasError ? trimmed : nil), autoHideMillis: hasError ? 4000 : 2500)
}

func shouldDismissHomeRefreshOverlayOnSwipe(dragPx: Float, thresholdPx: Float = 80) -> Bool { abs(dragPx) >= max(thresholdPx, 1) }