import Foundation

/// 上游 BatchDownloadDialogLayoutPolicy.kt 的 Swift 对照：批量下载弹窗高度计算。
enum BatchDownloadDialogLayoutPolicy {
    private static let maxHeightRatio: Double = 0.92
    private static let verticalChromeDp: Int = 268
    private static let qualityRowHeightDp: Int = 48
    private static let minCandidateListMaxHeightDp: Int = 120
    private static let defaultCandidateListMaxHeightDp: Int = 280

    static func resolveDialogMaxHeight(screenHeightDp: Int) -> Int {
        Int((Double(screenHeightDp) * maxHeightRatio).rounded())
    }

    static func resolveCandidateListMaxHeight(screenHeightDp: Int, qualityOptionCount: Int) -> Int {
        let available = resolveDialogMaxHeight(screenHeightDp: screenHeightDp)
            - verticalChromeDp
            - (max(qualityOptionCount, 1) * qualityRowHeightDp)
        return min(max(available, minCandidateListMaxHeightDp), defaultCandidateListMaxHeightDp)
    }
}
