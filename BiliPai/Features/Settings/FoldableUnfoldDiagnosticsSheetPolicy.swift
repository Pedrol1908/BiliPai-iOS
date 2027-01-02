import Foundation

/// 上游 settings/screen/FoldableUnfoldDiagnosticsSheet.kt 的 Swift 对照：折叠屏诊断（传感器报告模式 cont/onChange/oneShot/special 映射、可疑传感器摘要字符串格式与 13 项探针计数）。
struct StandaloneSensorProbeStateSpec: Equatable {
    var candidateCount: Int = 0
    var activeSensorName: String? = nil
    var isStandard: Bool = false
    var isCoarse: Bool = false
    var registered: Bool = false
    var registrationError: String? = nil
    var latestAngleDegrees: Int? = nil
    var totalRawEvents: Int64 = 0
    var movedEvents: Int64 = 0
    var rejectedEvents: Int64 = 0
    var lastRejectedRaw: Float? = nil
    var gyroRegistered: Bool = false
    var gyroEvents: Int64 = 0
}

func foldableSensorReportingModeNameSpec(_ mode: Int) -> String {
    switch mode {
    case 0: return "cont"
    case 1: return "onChange"
    case 2: return "oneShot"
    case 3: return "special"
    default: return "\(mode)"
    }
}

func formatSuspiciousSensorSummarySpec(name: String, type: Int, stringType: String, resolution: Float, range: Float, reportingMode: Int, wakeUp: Bool) -> String {
    "\(name)(type=\(type),str=\(stringType),res=\(resolution),range=\(range),mode=\(foldableSensorReportingModeNameSpec(reportingMode)),wake=\(wakeUp))"
}

func resolveFoldableDiagnosticFindingKindSpec(candidateCount: Int, registered: Bool, registrationError: String?) -> String {
    if registrationError != nil { return "REGISTRATION_ERROR" }
    if candidateCount == 0 { return "NO_CANDIDATE" }
    return registered ? "OK" : "NOT_REGISTERED"
}