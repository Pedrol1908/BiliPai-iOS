import Foundation

/// 上游 home/HomeBatchDownload.kt 的 Swift 对照：首页批量下载（进入选择模式、已选集合、开始下载、对话框中报告与撤销提示、返回键退出选择模式）。
struct HomeBatchDownloadSpec: Equatable {
    var selectionModeActive: Bool
    var selectedCount: Int
    var canStartDownload: Bool
    var showsProgressToolbar: Bool
    var showsReportDialog: Bool
    var showsUndoSnackbar: Bool
}

func resolveHomeBatchDownloadSpec(selectionModeActive: Bool, selectedBvids: Set<String>, isRunning: Bool, reportAvailable: Bool, undoAvailable: Bool) -> HomeBatchDownloadSpec {
    let count = selectedBvids.count
    return HomeBatchDownloadSpec(selectionModeActive: selectionModeActive, selectedCount: count, canStartDownload: selectionModeActive && count > 0 && !isRunning, showsProgressToolbar: selectionModeActive, showsReportDialog: reportAvailable, showsUndoSnackbar: undoAvailable)
}

func shouldExitHomeBatchSelectionOnBack(selectionModeActive: Bool) -> Bool { selectionModeActive }
func shouldToggleHomeBatchVideoSelection(currentlySelected: Bool) -> Bool { !currentlySelected }