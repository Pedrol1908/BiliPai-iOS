import Foundation

/// 上游 web/WebViewScreen.kt 的 Swift 对照：Web 页面外壳（路由参数默认值：title 空、mobileUserAgent false、各原生跳转回调可空、extraActionLabel 空、active true、keepHistoryOnNativeLink false、sheetHeightFraction 空；需要外部打开时先过节流门，非活跃或门未通过直接返回，打开失败回退 toast w15_web_no_app 并释放门，成功后回调返回；页面按 url 重建；仅有 sheetHeightFraction 时才挂弹层宿主；保存态 launched/history/resumeUrl 与 launchRequest 计数；resumeUrl 非空且活跃时监听生命周期：未启动期间 ON_STOP 置停、随后 ON_START 递增 launchRequest 触发重载）。
struct WebViewRouteSpec: Equatable {
    var url: String = ""
    var title: String? = nil
    var mobileUserAgent: Bool = false
    var extraActionLabel: String? = nil
    var active: Bool = true
    var keepHistoryOnNativeLink: Bool = false
    var sheetHeightFraction: Float? = nil
}

struct WebViewNativeLinkCallbacksSpec: Equatable {
    var onVideo: Bool = false
    var onSpace: Bool = false
    var onLive: Bool = false
    var onDynamic: Bool = false
    var onBangumi: Bool = false
    var onMusic: Bool = false
    var onMatch: Bool = false
    var onArticleCollection: Bool = false
    var onNativeLink: Bool = false
    var onExtraAction: Bool = false
}

let WEB_VIEW_NO_APP_TOAST_RESOURCE = "w15_web_no_app"

func shouldLaunchWebExternallySpec(externalUrl: Bool, active: Bool, gateAcquired: Bool) -> Bool {
    externalUrl && active && gateAcquired
}

func resolveWebViewOpenFailureActionSpec() -> (releaseGate: Bool, toastResource: String) {
    (true, WEB_VIEW_NO_APP_TOAST_RESOURCE)
}

func shouldAttachWebSheetHostSpec(sheetHeightFraction: Float?) -> Bool {
    sheetHeightFraction != nil
}

func shouldObserveWebResumeLifecycleSpec(active: Bool, resumeUrl: String?) -> Bool {
    active && resumeUrl != nil
}

func resolveWebViewLifecycleTransitionSpec(event: String, stopped: Bool, launched: Bool, launchRequest: Int) -> (stopped: Bool, launchRequest: Int, increment: Bool) {
    if event == "ON_STOP" && !launched { return (true, launchRequest, false) }
    if event == "ON_START" && stopped { return (false, launchRequest + 1, true) }
    return (stopped, launchRequest, false)
}

func resolveWebViewLaunchRequestAfterIncrementSpec(current: Int) -> Int {
    current + 1
}

func resolveWebViewExtraActionLabelSpec(label: String?) -> String? {
    guard let l = label, !l.trimmingCharacters(in: .whitespaces).isEmpty else { return nil }
    return label
}

func resolveWebViewInitialSaveableStateSpec() -> (launched: Bool, history: String?, resumeUrl: String?, launchRequest: Int) {
    (false, nil, nil, 0)
}

func resolveWebViewUrlTrimSpec(_ url: String) -> String {
    url.trimmingCharacters(in: .whitespacesAndNewlines)
}

func resolveWebViewNativeLinkHistoryPolicySpec(keepHistoryOnNativeLink: Bool) -> String {
    keepHistoryOnNativeLink ? "keep" : "reset"
}

func shouldDelayWebExternalOpenAfterFailureSpec() -> Bool {
    false
}

func shouldResetWebGateOnSuccessSpec() -> Bool {
    false
}

func resolveWebViewKeyIdentitySpec(url: String) -> String {
    url
}

func shouldLaunchWebSheetForHiddenFractionSpec(fraction: Float?) -> Bool {
    guard let f = fraction else { return false }
    return f > 0
}