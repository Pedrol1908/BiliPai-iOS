import Foundation

/// 上游 plugin/PluginEntryIcons.kt 的 Swift 对照：插件入口矢量图标规格（SponsorBlock 降落伞 / 内容过滤卡片，24dp 网格、1.75 描边圆头圆角）。
struct PluginEntryIconSpec: Equatable {
    var name: String
    var widthDp: Int = 24
    var heightDp: Int = 24
    var viewportWidth: Float = 24
    var viewportHeight: Float = 24
    var strokeWidth: Float = 1.75
    var strokeCapRound: Bool = true
    var strokeJoinRound: Bool = true
}

func resolveSponsorBlockEntryIconSpec() -> PluginEntryIconSpec {
    PluginEntryIconSpec(name: "SponsorBlockParachute")
}

func resolveContentFilterEntryIconSpec() -> PluginEntryIconSpec {
    PluginEntryIconSpec(name: "ContentFilterCard")
}

func shouldPluginEntryIconsDependOnNetwork() -> Bool { false }