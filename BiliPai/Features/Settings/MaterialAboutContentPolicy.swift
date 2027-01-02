import Foundation

/// 上游 settings/ui/MaterialAboutContent.kt 的 Swift 对照：Material 关于页内容（版本号展示与复制、开源许可/项目主页入口、圆形应用图标与自适应宽度）。
struct MaterialAboutContentSpec: Equatable {
    var appName: String = "BiliPai"
    var versionName: String
    var versionCode: Int
    var versionLabel: String
    var canCopyVersion: Bool = true
    var showsOpenSourceLicenses: Bool = true
    var showsProjectHome: Bool = true
    var circularAppIcon: Bool = true
}

func resolveMaterialAboutContentSpec(versionName: String?, versionCode: Int) -> MaterialAboutContentSpec {
    let name = versionName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let resolved = name.isEmpty ? "未知版本" : name
    return MaterialAboutContentSpec(versionName: resolved, versionCode: max(versionCode, 0), versionLabel: "\(resolved) (\(max(versionCode, 0)))")
}

func resolveMaterialAboutCopiedVersionText(_ spec: MaterialAboutContentSpec) -> String { spec.versionLabel }