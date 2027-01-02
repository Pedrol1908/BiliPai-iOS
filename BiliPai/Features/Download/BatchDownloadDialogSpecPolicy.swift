import Foundation

/// 上游 download/BatchDownloadDialog.kt 的 Swift 对照：批量下载选择弹层（可选画质 = 传入画质列表追加「音频」项 w12_audio 后构成；偏好状态由可选画质与当前画质初始化，初始化失败则不渲染；弹层支持预测性返回；内容参数含标题、候选列表、已下载视频 id 集合与音频已下载 id 集合、加载中标记、展开失败计数与重试回调、按视频分组标记、候选加载提示、合集展开文案与展开回调、VIP 画质集合；确认回调携带所选画质/下载选项/已选候选）。
let BATCH_DOWNLOAD_AUDIO_LABEL_RESOURCE = "w12_audio"

struct BatchDownloadDialogInputSpec: Equatable {
    var title: String = ""
    var candidateCount: Int = 0
    var qualityOptionCount: Int = 0
    var currentQuality: Int = 0
    var downloadedIdsCount: Int = 0
    var audioDownloadedIdsCount: Int = 0
    var isLoadingCandidates: Bool = false
    var failedExpansionCount: Int = 0
    var groupPartsByVideo: Bool = false
    var hasCandidateLoadNotice: Bool = false
    var hasCollectionExpand: Bool = false
    var vipQualityCount: Int = 0
}

func resolveBatchDownloadSelectableQualitiesCountSpec(qualityOptionCount: Int) -> Int {
    qualityOptionCount + 1
}

func shouldDetachBatchDownloadSheetOnPreferenceInitFailureSpec(preferencesReady: Bool) -> Bool {
    !preferencesReady
}

func shouldShowBatchExpansionFailureRetrySpec(failedExpansionCount: Int, hasRetry: Bool) -> Bool {
    failedExpansionCount > 0 && hasRetry
}

func resolveBatchDownloadInitialSelectedCountSpec(candidates: Int, downloaded: Int) -> Int {
    max(candidates - downloaded, 0)
}

func shouldGroupBatchPartsByVideoSpec(groupPartsByVideo: Bool) -> Bool {
    groupPartsByVideo
}

func shouldTreatQualityAsVipSpec(qualityId: Int, vipQualityIds: Set<Int>) -> Bool {
    vipQualityIds.contains(qualityId)
}

func shouldAllowBatchConfirmWithSelectionSpec(selectedCount: Int) -> Bool {
    selectedCount > 0
}

func resolveBatchDownloadConfirmPayloadSpec(qualityId: Int, selectedCount: Int) -> (Int, Int) {
    (qualityId, selectedCount)
}

func shouldShowBatchCandidateLoadingSpec(isLoadingCandidates: Bool, candidateCount: Int) -> Bool {
    isLoadingCandidates && candidateCount == 0
}

func shouldShowBatchCandidateNoticeSpec(hasNotice: Bool) -> Bool {
    hasNotice
}

func shouldEnableBatchCollectionExpandSpec(hasLabel: Bool, hasCallback: Bool) -> Bool {
    hasLabel && hasCallback
}

func shouldMarkCandidateDownloadedSpec(candidateId: String, downloadedIds: Set<String>) -> Bool {
    downloadedIds.contains(candidateId)
}

func shouldMarkCandidateAudioDownloadedSpec(candidateId: String, audioDownloadedIds: Set<String>) -> Bool {
    audioDownloadedIds.contains(candidateId)
}

func resolveBatchDownloadAudioQualityIdSpec(videoQualityIds: [Int]) -> Int {
    // 音频选项作为追加项位于视频画质之后，取最大值+1 作为稳定 id。
    (videoQualityIds.max() ?? 0) + 1
}

func shouldAllowBatchDismissSpec() -> Bool {
    true
}

func resolveBatchDownloadSheetContentParamCountSpec() -> Int {
    15
}

func shouldUseBatchPredictiveBackSpec() -> Bool {
    true
}

func resolveBatchDownloadPreferredQualitySpec(currentQuality: Int, availableIds: [Int]) -> Int {
    availableIds.contains(currentQuality) ? currentQuality : (availableIds.first ?? currentQuality)
}

func shouldDeduplicateBatchCandidatesByIdSpec() -> Bool {
    true
}

func resolveBatchDownloadSelectionSummarySpec(total: Int, selected: Int) -> String {
    "\(selected)/\(total)"
}