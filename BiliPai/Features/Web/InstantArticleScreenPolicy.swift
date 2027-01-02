import Foundation

/// 上游 web/InstantArticleScreen.kt 的 Swift 对照：即时文章阅读页（ViewModel 键 instant-article:{url}；url 变化触发 load；状态 NativeRedirect 走原生重定向回调、FallbackToBrowser 有回调则转发（标题空回退 initialTitle）否则用隐私回退打开后返回；隐私回退未打开时退回系统打开并失败提示 w15_web_no_app；复制原文链接 toast link_preview_copied_toast；分享文本为「标题\n链接」或纯链接，失败提示 external_link_unavailable；正文阅读：图片取 FeedBlock.Image 去重 URL 列表、文本缩放三档 1.0/1.15/0.9（菜单文案随当前值切换为标准/小/大）、加载与重定向/回退态显示 initialTitle（限宽 720dp，内边距 20/24）；标题栏绿字 w15_web_instant_read、返回 w15_back、打开原文 w15_web_open_orig、更多 common_more；图片预览打开期间禁用状态栏滚回顶）。
let INSTANT_ARTICLE_VM_KEY_PREFIX = "instant-article:"
let INSTANT_ARTICLE_TEXT_SCALE_STANDARD: Float = 1.0
let INSTANT_ARTICLE_TEXT_SCALE_SMALL: Float = 0.9
let INSTANT_ARTICLE_TEXT_SCALE_LARGE: Float = 1.15
let INSTANT_ARTICLE_SCALE_EPSILON: Float = 0.05
let INSTANT_ARTICLE_TITLE_MAX_WIDTH_DP: Float = 720
let INSTANT_ARTICLE_LOADING_PADDING_H_DP: Float = 20
let INSTANT_ARTICLE_LOADING_PADDING_V_DP: Float = 24
let INSTANT_ARTICLE_CMP_PADDING_H_DP: Float = 16
let INSTANT_ARTICLE_MENU_ICON_DP: Float = 18
let INSTANT_ARTICLE_TITLE_RESOURCE = "w15_web_instant_read"
let INSTANT_ARTICLE_BACK_RESOURCE = "w15_back"
let INSTANT_ARTICLE_OPEN_ORIG_RESOURCE = "w15_web_open_orig"
let INSTANT_ARTICLE_MORE_RESOURCE = "common_more"
let INSTANT_ARTICLE_SCALE_STANDARD_RESOURCE = "instant_article_text_scale_standard"
let INSTANT_ARTICLE_SCALE_SMALL_RESOURCE = "instant_article_text_scale_small"
let INSTANT_ARTICLE_SCALE_LARGE_RESOURCE = "instant_article_text_scale_large"
let INSTANT_ARTICLE_COPY_LINK_RESOURCE = "link_preview_action_copy_link"
let INSTANT_ARTICLE_SHARE_LINK_RESOURCE = "link_preview_action_share_link"
let INSTANT_ARTICLE_COPIED_TOAST_RESOURCE = "link_preview_copied_toast"
let INSTANT_ARTICLE_NO_APP_RESOURCE = "w15_web_no_app"
let INSTANT_ARTICLE_SHARE_FAILED_RESOURCE = "external_link_unavailable"

func resolveInstantArticleViewModelKeySpec(url: String) -> String {
    INSTANT_ARTICLE_VM_KEY_PREFIX + url
}

func resolveInstantArticleNextTextScaleSpec(current: Float) -> Float {
    if current < INSTANT_ARTICLE_TEXT_SCALE_STANDARD - INSTANT_ARTICLE_SCALE_EPSILON { return INSTANT_ARTICLE_TEXT_SCALE_STANDARD }
    if current > INSTANT_ARTICLE_TEXT_SCALE_STANDARD + INSTANT_ARTICLE_SCALE_EPSILON { return INSTANT_ARTICLE_TEXT_SCALE_SMALL }
    return INSTANT_ARTICLE_TEXT_SCALE_LARGE
}

func resolveInstantArticleScaleMenuLabelResourceSpec(current: Float) -> String {
    if current < INSTANT_ARTICLE_TEXT_SCALE_STANDARD - INSTANT_ARTICLE_SCALE_EPSILON { return INSTANT_ARTICLE_SCALE_STANDARD_RESOURCE }
    if current > INSTANT_ARTICLE_TEXT_SCALE_STANDARD + INSTANT_ARTICLE_SCALE_EPSILON { return INSTANT_ARTICLE_SCALE_SMALL_RESOURCE }
    return INSTANT_ARTICLE_SCALE_LARGE_RESOURCE
}

func resolveInstantArticleFallbackTitleSpec(currentTitle: String, initialTitle: String) -> String {
    currentTitle.trimmingCharacters(in: .whitespaces).isEmpty ? initialTitle : currentTitle
}

func resolveInstantArticleShareTextSpec(title: String, url: String) -> String {
    title.trimmingCharacters(in: .whitespaces).isEmpty ? url : title + "\n" + url
}

func resolveInstantArticleTargetUrlSpec(contentUrl: String?, fallbackUrl: String) -> String {
    guard let u = contentUrl, !u.isEmpty else { return fallbackUrl }
    return u
}

func shouldHandleInstantArticleFallbackSpec(hasFallbackCallback: Bool) -> String {
    hasFallbackCallback ? "forward" : "privacyFallbackThenBack"
}

func shouldShowInstantArticleLoadingTitleSpec(initialTitle: String) -> Bool {
    !initialTitle.trimmingCharacters(in: .whitespaces).isEmpty
}

func shouldEnableInstantArticleStatusBarScrollSpec(hasContent: Bool, imagePreviewOpen: Bool) -> Bool {
    hasContent && !imagePreviewOpen
}

func resolveInstantArticleImageUrlsSpec(urls: [String]) -> [String] {
    var seen = Set<String>()
    var out: [String] = []
    for u in urls where !seen.contains(u) {
        seen.insert(u)
        out.append(u)
    }
    return out
}

func resolveInstantArticleCopyLabelSpec() -> String {
    "w15_web_instant_read"
}

func resolveInstantArticleExternalOpenFailureToastSpec() -> String {
    INSTANT_ARTICLE_NO_APP_RESOURCE
}

func resolveInstantArticleImageAnchorKeySpec(url: String) -> String {
    url
}