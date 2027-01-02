import Foundation

/// 上游 aicu/AicuScreen.kt 的 Swift 对照：AI 评论（AICU）路由页（AicuRoute 接收 uid 可空、初始分类 AicuCategory、返回/打开目标路由/打开链接回调；ViewModel 由 AicuRepository、DataStoreAicuConsentStore 与 trending 加载器构造并按应用上下文记忆；初始化键 uid+初始分类；进入时若同意状态为 ACCEPTED 且表情表为空则拉取全局表情并修复图片 URL；订阅主页设置、生命周期返回时刷新；评论文本支持 RichCommentText 渲染与表情；需用户同意状态机与提示弹窗（AppAlertDialog）；支持复制文本与时间格式化（Instant/ZoneId/DateTimeFormatter）；内容区用沉浸式脚手架与状态栏滚动联动）。
let AICU_CONSENT_ACCEPTED = "ACCEPTED"

struct AicuRouteInputSpec: Equatable {
    var uid: Int64? = nil
    var initialCategory: String = ""
}

func shouldLoadAicuEmoteMapSpec(consentState: String, emoteMapEmpty: Bool) -> Bool {
    consentState == AICU_CONSENT_ACCEPTED && emoteMapEmpty
}

func resolveAicuInitKeySpec(uid: Int64?, initialCategory: String) -> String {
    "\(uid.map(String.init) ?? "me")|\(initialCategory)"
}

func shouldShowAicuConsentDialogSpec(consentState: String, hasExecuted: Bool) -> Bool {
    consentState == "REQUIRED" || (consentState == "DECLINED" && !hasExecuted)
}

func shouldBlockAicuContentWithoutConsentSpec(consentState: String) -> Bool {
    consentState != AICU_CONSENT_ACCEPTED
}

func resolveAicuCategoryKeysSpec() -> [String] {
    ["TRENDING", "FOLLOWING", "VIDEO"]
}

func shouldRefreshAicuOnLifecycleResumeSpec(event: String) -> Bool {
    event == "ON_RESUME"
}

func resolveAicuBackNavigationSpec() -> String {
    "onBack"
}

func shouldCopyAicuTextSpec(hasClipboard: Bool) -> Bool {
    hasClipboard
}

func resolveAicuItemTimeFormatSpec() -> String {
    "yyyy-MM-dd HH:mm"
}

func shouldOpenAicuTargetSpec(targetKey: String?) -> Bool {
    targetKey != nil
}

func resolveAicuTargetRouteKindSpec(kind: String) -> String {
    switch kind {
    case "video": return "videoDetail"
    case "user": return "space"
    case "dynamic": return "dynamicDetail"
    default: return "unknown"
    }
}

func shouldReloadAicuAfterConsentAcceptedSpec(consentState: String) -> Bool {
    consentState == AICU_CONSENT_ACCEPTED
}

func resolveAicuConsentStoreKindSpec() -> String {
    "DataStoreAicuConsentStore"
}

func shouldShowAicuEmoteRichTextSpec(emoteMapEmpty: Bool) -> Bool {
    !emoteMapEmpty
}

func resolveAicuListItemKeySpec(kind: String, id: String) -> String {
    "\(kind):\(id)"
}

func shouldPreserveAicuScrollOnRefreshSpec(refreshByUser: Bool) -> Bool {
    !refreshByUser
}

func shouldOpenAicuLinkNativelySpec(urlNonEmpty: Bool) -> Bool {
    urlNonEmpty
}

func resolveAicuInitialCategoryFallbackSpec() -> String {
    "TRENDING"
}

func shouldPreloadAicuTrendingSpec(uidIsNull: Bool) -> Bool {
    uidIsNull
}

func shouldFormatAicuCountSpec(kind: String) -> String {
    "FormatUtils"
}

func resolveAicuEmptyStateResourceSpec(category: String) -> String {
    category == "TRENDING" ? "aicu_empty_trending" : "aicu_empty_default"
}

func shouldRequestAicuFocusSpec(hasFocusRequest: Bool) -> Bool {
    hasFocusRequest
}

func resolveAicuConsentDialogActionSpec(accepted: Bool) -> String {
    accepted ? "acceptAndProceed" : "decline"
}