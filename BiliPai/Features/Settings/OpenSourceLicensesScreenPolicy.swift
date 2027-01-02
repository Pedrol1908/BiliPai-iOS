import Foundation

/// 上游 settings/screen/OpenSourceLicensesScreen.kt 的 Swift 对照：开源许可证页（数据类 OpenSourceLibrary 含 name/license/url/description；清单含 FlClash Liquid Indicator（GPL-3.0，固定提交链接）、Telegram / Nagram Chat Avatar Placement（GPL-2.0-or-later 按 GPLv3 分发，固定提交链接）、Flex Seed Scheme（BSD-3-Clause）、Kotlin / Jetpack Compose / AndroidX Activity-AppCompat-Core KTX / Material Components-Material 3 / Material Symbols / Miuix / AndroidX Media3-ExoPlayer / AndroidSVG / AndroidX Paging 等 Apache 2.0、Phosphor Icons MIT、Protocol Buffers Lite BSD-3-Clause；点击条目用系统打开链接，绑定 16b 开头的描述资源键与中文兜底文案）。
struct OpenSourceLibrarySpec: Equatable {
    let name: String
    let license: String
    let url: String
    let descriptionResource: String
    let descriptionFallback: String
}

func resolveCoreOpenSourceLibrariesSpec() -> [OpenSourceLibrarySpec] {
    [
        OpenSourceLibrarySpec(name: "FlClash Liquid Indicator", license: "GPL-3.0", url: "https://github.com/chen08209/FlClash/blob/8d4f9744948751f1273fe871e1d05276fac09b0e/lib/ui/navigation_dock.dart", descriptionResource: "w16b_oss_flclash", descriptionFallback: "液态玻璃指示器的独立形变弹簧参考；保留现有拖动效果，仅在停止后追加甩尾回弹"),
        OpenSourceLibrarySpec(name: "Telegram / Nagram Chat Avatar Placement", license: "GPL-2.0-or-later（按 GPLv3 分发）", url: "https://github.com/NextAlone/Nagram/blob/fb56ea9801e5de68c60f0152b444bbe2a0fda520/TMessagesProj/src/main/java/org/telegram/ui/ChatActivity.java", descriptionResource: "w16b_oss_tgalg", descriptionFallback: "聊天头像底部吸附与消息边界约束代码移植"),
        OpenSourceLibrarySpec(name: "Flex Seed Scheme", license: "BSD-3-Clause", url: "https://github.com/rydmike/flex_seed_scheme", descriptionResource: "w16b_oss_matkolor", descriptionFallback: "扩展调色板的色调表与配色规则（原生移植自 5.0.1）"),
        OpenSourceLibrarySpec(name: "Kotlin", license: "Apache 2.0", url: "https://github.com/JetBrains/kotlin", descriptionResource: "w16b_oss_kotlin", descriptionFallback: "Kotlin 语言、标准库与 Gradle 插件生态"),
        OpenSourceLibrarySpec(name: "Jetpack Compose", license: "Apache 2.0", url: "https://github.com/androidx/androidx", descriptionResource: "w16b_oss_compose", descriptionFallback: "现代化 Android UI 框架"),
        OpenSourceLibrarySpec(name: "AndroidX Activity / AppCompat / Core KTX", license: "Apache 2.0", url: "https://github.com/androidx/androidx", descriptionResource: "w16b_oss_androidx", descriptionFallback: "Activity Compose、AppCompat 与 Android 核心扩展"),
        OpenSourceLibrarySpec(name: "Material Components / Material 3", license: "Apache 2.0", url: "https://github.com/material-components/material-components-android", descriptionResource: "w16b_oss_m3", descriptionFallback: "Material Design 组件与主题系统"),
        OpenSourceLibrarySpec(name: "Phosphor Icons", license: "MIT", url: "https://github.com/phosphor-icons/core", descriptionResource: "w16b_oss_phosphor", descriptionFallback: "设置界面使用的 Regular 矢量字形"),
        OpenSourceLibrarySpec(name: "Material Symbols", license: "Apache 2.0", url: "https://github.com/google/material-design-icons", descriptionResource: "w16b_oss_ms_icons", descriptionFallback: "界面使用的 Outlined 矢量字形"),
        OpenSourceLibrarySpec(name: "Miuix", license: "Apache 2.0", url: "https://github.com/compose-miuix-ui/miuix", descriptionResource: "w16b_oss_miuix", descriptionFallback: "Miuix Compose 组件、偏好设置组件、模糊能力及弹窗预测性返回交互参考"),
        OpenSourceLibrarySpec(name: "AndroidX Media3 / ExoPlayer", license: "Apache 2.0", url: "https://github.com/androidx/media", descriptionResource: "w16b_oss_media3", descriptionFallback: "音视频播放器、HLS/DASH、会话与数据源"),
        OpenSourceLibrarySpec(name: "AndroidSVG", license: "Apache 2.0", url: "https://github.com/BigBadaboom/androidsvg", descriptionResource: "w16b_oss_lottie", descriptionFallback: "WebMask SVG 裁切路径与遮罩渲染"),
        OpenSourceLibrarySpec(name: "AndroidX Paging", license: "Apache 2.0", url: "https://github.com/androidx/androidx", descriptionResource: "w16b_oss_paging", descriptionFallback: "列表分页、加载状态与失败重试"),
        OpenSourceLibrarySpec(name: "Protocol Buffers Lite", license: "BSD-3-Clause", url: "https://github.com/protocolbuffers/protobuf", descriptionResource: "w16b_oss_proto", descriptionFallback: "网络消息字段编解码")
    ]
}

func resolveOpenSourceLicenseNamesSpec() -> [String] {
    resolveCoreOpenSourceLibrariesSpec().map { $0.name }
}

func resolveOpenSourceLicenseCountSpec() -> Int {
    resolveCoreOpenSourceLibrariesSpec().count
}

func shouldOpenOpenSourceLicenseUrlSpec(_ url: String) -> Bool {
    !url.trimmingCharacters(in: .whitespaces).isEmpty
}

func resolveOpenSourceLicenseSearchSpec(name: String) -> OpenSourceLibrarySpec? {
    resolveCoreOpenSourceLibrariesSpec().first { $0.name == name }
}

func resolveOpenSourceLicenseByUrlCountSpec(url: String) -> Int {
    resolveCoreOpenSourceLibrariesSpec().filter { $0.url == url }.count
}

func shouldShowOpenSourceDescriptionSpec(_ description: String) -> Bool {
    !description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
}

func resolveOpenSourceLicenseIdSpec(_ name: String) -> String {
    name.lowercased().replacingOccurrences(of: " ", with: "-")
}

func resolveOpenSourceLicenseBoundNullSpec() -> OpenSourceLibrarySpec? {
    nil
}

func resolveOpenSourceFilePathGuaranteeSpec() -> Bool {
    true
}