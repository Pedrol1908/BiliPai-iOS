import Foundation

/// 上游 settings/share/MaterialSettingsTransferActions.kt 的 Swift 对照：设置迁移四操作（导出文件/分享导出文件/从文件导入/保存）共享忙碌状态与 8dp 间距。
enum MaterialSettingsTransferAction: String, CaseIterable, Equatable {
    case exportFile = "exportFile", shareFile = "shareFile", importFile = "importFile", save = "save"

    var label: String {
        switch self {
        case .exportFile: return "导出到文件"
        case .shareFile: return "分享导出文件"
        case .importFile: return "从文件导入"
        case .save: return "保存"
        }
    }
}

struct MaterialSettingsTransferActionsSpec: Equatable {
    var enabled: Bool
    var verticalSpacingDp: Int = 8
    var actions: [MaterialSettingsTransferAction] = MaterialSettingsTransferAction.allCases
    var fillsWidth: Bool = true
}

func resolveMaterialSettingsTransferActionsSpec(enabled: Bool) -> MaterialSettingsTransferActionsSpec {
    MaterialSettingsTransferActionsSpec(enabled: enabled)
}

func isMaterialSettingsTransferActionEnabled(_ action: MaterialSettingsTransferAction, enabled: Bool) -> Bool { enabled }