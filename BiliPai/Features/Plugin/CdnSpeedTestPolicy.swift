import Foundation

/// 上游 plugin/CdnSpeedTest.kt 的 Swift 对照：CDN 测速（示例视频 BV1fK4y1t7hj/cid 196018899、512KB 采样、30 分钟结果 TTL、单测互斥与偏好应用比较）。
let CDN_SPEED_TEST_SAMPLE_BVID = "BV1fK4y1t7hj"
let CDN_SPEED_TEST_SAMPLE_CID: Int64 = 196018899
let CDN_SPEED_TEST_SAMPLE_BYTES = 512 * 1024
let CDN_SPEED_RESULT_TTL_MS: Int64 = 30 * 60 * 1000

struct CdnSpeedResultSpec: Equatable {
    var preference: String
    var bytesPerSecond: Int64?
    var responseMs: Int64?
    var host: String?
}

func isCdnSpeedResultFresh(measuredAtMs: Int64, nowMs: Int64) -> Bool {
    let age = nowMs - measuredAtMs
    return age >= 0 && age <= CDN_SPEED_RESULT_TTL_MS
}

func resolveCdnSpeedTestApplyComparison(currentPreference: String, measuredPreference: String, measuredBytesPerSecond: Int64?) -> String {
    if currentPreference == measuredPreference { return "SAME" }
    guard let speed = measuredBytesPerSecond, speed > 0 else { return "KEEP_CURRENT" }
    return "APPLY_MEASURED"
}

func shouldSerializeCdnSpeedTests() -> Bool { true }