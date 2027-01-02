import Foundation

/// 上游 settings/diagnostics/PerformanceCaptureConsentContent.kt 的 Swift 对照：性能采集知情说明（采集时长/标记锁定/记录范围/隐私边界与排版规格）。
struct PerformanceConsentParagraph: Equatable {
    var title: String
    var body: String
}

let PERFORMANCE_CAPTURE_MAX_DURATION_MINUTES = 15
let PERFORMANCE_CAPTURE_MARKER_LOCK_SECONDS = 30
let PERFORMANCE_CONSENT_PARAGRAPH_SPACING_DP = 12
let PERFORMANCE_CONSENT_LEAD = "帮助开发者排查页面滑动和切换时的卡顿。"

func resolvePerformanceConsentParagraphs() -> [PerformanceConsentParagraph] {
    [
        PerformanceConsentParagraph(title: "测试方法", body: "开启后顶部会显示可拖动采集条，正常使用并复现卡顿（建议 1～5 分钟）。遇到卡顿时点采集条上的“标记”锁定前 30 秒，点“结束”立即保存并补充说明后分享给开发者。最长采集 15 分钟，后台自动暂停。"),
        PerformanceConsentParagraph(title: "记录内容", body: "页面卡顿、HWUI 渲染各阶段耗时、主线程 ≥120ms 阻塞精简调用栈（仅类/方法/行号），以及 CPU、GC、内存、温控、视觉配置和页面/播放器同步耗时；不包含解码与缓冲专项数据。"),
        PerformanceConsentParagraph(title: "隐私说明", body: "不记录账号、观看内容、搜索词、参数值或网络请求明细。报告保存在本机，仅在你主动分享时离开设备。")
    ]
}

func performanceConsentTextAlignsStart() -> Bool { true }
func performanceConsentBodyCentered() -> Bool { false }
func performanceConsentParagraphSpacingDp() -> Int { PERFORMANCE_CONSENT_PARAGRAPH_SPACING_DP }
func performanceConsentMaxDurationMinutes() -> Int { PERFORMANCE_CAPTURE_MAX_DURATION_MINUTES }
func performanceConsentMarkerLockSeconds() -> Int { PERFORMANCE_CAPTURE_MARKER_LOCK_SECONDS }