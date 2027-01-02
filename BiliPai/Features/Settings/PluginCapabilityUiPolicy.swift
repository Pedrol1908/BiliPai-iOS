import Foundation

/// 上游 settings/PluginCapabilityUiPolicy.kt 的 Swift 对照：插件能力 UI 模型（能力标签/描述/显式授权要求、皮肤包预览字段与已安装皮肤可删条件）。
struct PluginCapabilityUiModelSpec: Equatable {
    var capability: String
    var label: String
    var description: String
    var requiresExplicitApproval: Bool
}

struct InstalledUiSkinPreviewUiModelSpec: Equatable {
    var title: String
    var subtitle: String
    var packageHashText: String
    var assetSummaryText: String
    var sourceText: String
    var licenseText: String
    var canDelete: Bool
}

func resolvePluginCapabilityUiModelSpec(capability: String, label: String, description: String, dangerous: Bool) -> PluginCapabilityUiModelSpec {
    PluginCapabilityUiModelSpec(capability: capability, label: label, description: description, requiresExplicitApproval: dangerous)
}

func resolveInstalledUiSkinPreviewUiModelSpec(title: String, subtitle: String, packageHashText: String, assetCount: Int, sourceText: String, licenseText: String, builtIn: Bool) -> InstalledUiSkinPreviewUiModelSpec {
    InstalledUiSkinPreviewUiModelSpec(title: title, subtitle: subtitle, packageHashText: packageHashText, assetSummaryText: "资源 \(max(assetCount, 0)) 项", sourceText: sourceText, licenseText: licenseText, canDelete: !builtIn)
}

func shouldRequestExplicitApprovalForPluginCapability(_ model: PluginCapabilityUiModelSpec) -> Bool { model.requiresExplicitApproval }