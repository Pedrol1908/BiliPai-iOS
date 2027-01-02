import Foundation

/// 上游 video/haptics/OfficialVibrationTrackParser.kt 的 Swift 对照：官方 .ahap / RichTap .he 振动轨道解析、包络/波形构建与时间线游标推进。
let MAX_OFFICIAL_VIBRATION_TRACK_BYTES = 4 * 1024 * 1024

struct OfficialVibrationCurvePoint: Equatable {
    var offsetMs: Int64
    var intensity: Float
    var sharpness: Float
}

struct OfficialVibrationEnvelopeCapabilities: Equatable {
    var maxSize: Int
    var minControlPointDurationMillis: Int64
    var maxControlPointDurationMillis: Int64
    var maxDurationMillis: Int64

    var isValid: Bool {
        maxSize >= 2 && minControlPointDurationMillis > 0 && maxControlPointDurationMillis >= minControlPointDurationMillis && maxDurationMillis >= minControlPointDurationMillis
    }
}

struct OfficialVibrationEnvelopePoint: Equatable {
    var intensity: Float
    var sharpness: Float
    var durationMs: Int64
}

struct OfficialVibrationEnvelopeSpec: Equatable {
    var initialSharpness: Float
    var points: [OfficialVibrationEnvelopePoint]
}

struct OfficialVibrationWaveformSpec: Equatable {
    var timings: [Int64]
    var amplitudes: [Int]
}

struct OfficialVibrationPrimitiveStep: Equatable {
    var primitiveId: Int
    var scale: Float
}

struct OfficialVibrationEvent: Equatable {
    var timeMs: Int64
    var durationMs: Int64
    var isContinuous: Bool
    var intensity: Float
    var sharpness: Float
    var curvePoints: [OfficialVibrationCurvePoint] = []
}

enum OfficialVibrationCursorStep: Equatable {
    case idle
    case seeked
    case trigger(OfficialVibrationEvent)
}

private func vibrationNumber(_ value: Any?) -> Double? {
    if let n = value as? NSNumber { return n.doubleValue }
    if let s = value as? String { return Double(s) }
    return nil
}

private func vibrationBool(_ value: Any?) -> Bool? {
    if let b = value as? Bool { return b }
    if let n = value as? NSNumber { return n.intValue != 0 }
    return nil
}

private func vibrationString(_ value: Any?) -> String? { value as? String }

private func clampVibration(_ value: Double, _ low: Double = 0, _ high: Double = 1) -> Float {
    Float(min(max(value, low), high))
}

/// 解析单个 AHAP 事件对象（EventType/HapticTransient 或 HapticContinuous）。
private func parseAhapEvent(_ obj: [String: Any], baseOffsetMs: Double) -> OfficialVibrationEvent? {
    guard let rawType = vibrationString(obj["EventType"])?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() else { return nil }
    let isContinuous: Bool
    let timeMs: Int64
    var durationMs: Int64 = 0
    switch rawType {
    case "haptictransient":
        isContinuous = false
        timeMs = Int64((baseOffsetMs + (vibrationNumber(obj["Time"]) ?? 0)).rounded())
    case "hapticcontinuous":
        isContinuous = true
        timeMs = Int64((baseOffsetMs + (vibrationNumber(obj["Time"]) ?? 0)).rounded())
        durationMs = max(Int64((vibrationNumber(obj["EventDuration"]) ?? 0).rounded()), 0)
    default: return nil
    }
    var intensity: Double = 1
    var sharpness: Double = 0.5
    if let params = obj["EventParameters"] as? [Any] {
        for param in params {
            guard let p = param as? [String: Any], let id = vibrationString(p["ParameterID"]) else { continue }
            let value = vibrationNumber(p["ParameterValue"]) ?? 0
            if id == "HapticIntensity" { intensity = value }
            else if id == "HapticSharpness" { sharpness = value }
        }
    }
    return OfficialVibrationEvent(timeMs: max(timeMs, 0), durationMs: durationMs, isContinuous: isContinuous, intensity: clampVibration(intensity), sharpness: clampVibration(sharpness))
}

/// 兼容 RichTap .he v1/v2 的常见字段（type/start/duration/amplitude/frequency 或 EventType 变体）。
private func parseRichTapEvent(_ obj: [String: Any], baseOffsetMs: Double) -> OfficialVibrationEvent? {
    let rawType = (vibrationString(obj["type"]) ?? vibrationString(obj["Type"]) ?? "").lowercased()
    let isContinuous = rawType.contains("continuous") || rawType == "2" || vibrationNumber(obj["duration"]) != nil || vibrationNumber(obj["durationMs"]) != nil
    let startValue = vibrationNumber(obj["start"]) ?? vibrationNumber(obj["startTime"]) ?? vibrationNumber(obj["time"]) ?? 0
    let timeMs = Int64((baseOffsetMs + (startValue > 1_000_000 ? startValue / 1_000 : startValue)).rounded())
    var durationMs: Int64 = 0
    if let rawDuration = vibrationNumber(obj["duration"]) ?? vibrationNumber(obj["durationMs"]) {
        durationMs = rawDuration > 10_000 ? Int64(rawDuration.rounded()) : Int64((rawDuration * 1000).rounded())
    }
    if timeMs < 0 { return nil }
    let rawIntensity = vibrationNumber(obj["amplitude"]) ?? vibrationNumber(obj["intensity"]) ?? vibrationNumber(obj["strength"]) ?? 1
    let rawSharpness = vibrationNumber(obj["frequency"]) ?? vibrationNumber(obj["sharpness"]) ?? 0.5
    let intensity = rawIntensity > 1 ? rawIntensity / 100.0 : rawIntensity
    let sharpness = rawSharpness > 1 ? rawSharpness / 100.0 : rawSharpness
    return OfficialVibrationEvent(timeMs: timeMs, durationMs: isContinuous ? max(durationMs, 1) : 0, isContinuous: isContinuous, intensity: clampVibration(intensity), sharpness: clampVibration(sharpness))
}

private func collectPatternEvents(_ array: [Any], baseOffsetMs: Double, output: inout [(index: Int, event: OfficialVibrationEvent)]) {
    for item in array {
        guard let itemObj = item as? [String: Any] else { continue }
        let eventObj = (itemObj["Event"] as? [String: Any]) ?? itemObj
        let parsed = parseAhapEvent(eventObj, baseOffsetMs: baseOffsetMs) ?? parseRichTapEvent(eventObj, baseOffsetMs: baseOffsetMs)
        guard let event = parsed else { continue }
        output.append((output.count, event))
    }
}

/// 解析官方振动轨道为按时间排序的不可变时间线；输入非法或超过 4MB 时返回空数组。
func parseOfficialVibrationTimeline(_ rawJson: String) -> [OfficialVibrationEvent] {
    if rawJson.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return [] }
    if rawJson.utf8.count > MAX_OFFICIAL_VIBRATION_TRACK_BYTES { return [] }
    guard let data = rawJson.data(using: .utf8), let root = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] else { return [] }
    var indexed: [(index: Int, event: OfficialVibrationEvent)] = []
    if let patterns = root["PatternList"] as? [Any] {
        for item in patterns {
            guard let entry = item as? [String: Any] else { continue }
            let absoluteMs = min(max(vibrationNumber(entry["AbsoluteTime"]) ?? 0, 0), Double(Int64.max))
            if let subPattern = entry["Pattern"] as? [Any] { collectPatternEvents(subPattern, baseOffsetMs: absoluteMs, output: &indexed) }
        }
    }
    if let pattern = root["Pattern"] as? [Any] { collectPatternEvents(pattern, baseOffsetMs: 0, output: &indexed) }
    if let pattern = root["patterns"] as? [Any] { collectPatternEvents(pattern, baseOffsetMs: 0, output: &indexed) }
    if indexed.isEmpty { return [] }
    indexed.sort { a, b in a.event.timeMs != b.event.timeMs ? a.event.timeMs < b.event.timeMs : a.index < b.index }
    return indexed.map { $0.event }
}

/// 将连续事件的曲线点与瞬态事件展开为硬件包络规格；不满足能力约束返回 nil。
func buildOfficialVibrationEnvelope(events: [OfficialVibrationEvent], capabilities: OfficialVibrationEnvelopeCapabilities) -> OfficialVibrationEnvelopeSpec? {
    if !capabilities.isValid || events.isEmpty { return nil }
    var points: [OfficialVibrationEnvelopePoint] = []
    var initialSharpness: Float = 0
    var first = true
    for event in events {
        if first { initialSharpness = event.sharpness; first = false }
        if event.isContinuous {
            let curve = event.curvePoints.isEmpty ? [OfficialVibrationCurvePoint(offsetMs: 0, intensity: event.intensity, sharpness: event.sharpness)] : event.curvePoints
            for (index, point) in curve.enumerated() {
                let nextOffset = index + 1 < curve.count ? curve[index + 1].offsetMs : max(event.durationMs, point.offsetMs)
                var duration = max(nextOffset - point.offsetMs, 0)
                duration = min(max(duration, capabilities.minControlPointDurationMillis), capabilities.maxControlPointDurationMillis)
                points.append(OfficialVibrationEnvelopePoint(intensity: min(max(point.intensity, 0), 1), sharpness: min(max(point.sharpness, 0), 1), durationMs: duration))
                if points.count >= capabilities.maxSize { break }
            }
        } else {
            let duration = min(max(max(event.durationMs, 1), capabilities.minControlPointDurationMillis), capabilities.maxControlPointDurationMillis)
            points.append(OfficialVibrationEnvelopePoint(intensity: min(max(event.intensity, 0), 1), sharpness: min(max(event.sharpness, 0), 1), durationMs: duration))
        }
        if points.count >= capabilities.maxSize { break }
    }
    if points.isEmpty { return nil }
    return OfficialVibrationEnvelopeSpec(initialSharpness: initialSharpness, points: points)
}

/// 生成 API 26–35 波形：首项为起始延迟（0），后续为每段时长与 1..255 振幅；总时长不超过能力上限。
func buildOfficialVibrationWaveform(events: [OfficialVibrationEvent], maxDurationMillis: Int64) -> OfficialVibrationWaveformSpec? {
    if events.isEmpty || maxDurationMillis <= 0 { return nil }
    var timings: [Int64] = [0]
    var amplitudes: [Int] = [0]
    var cursorMs: Int64 = 0
    for event in events {
        if event.timeMs > cursorMs {
            timings.append(event.timeMs - cursorMs)
            amplitudes.append(0)
            cursorMs = event.timeMs
        }
        let duration = event.isContinuous ? max(event.durationMs, 1) : 20
        if cursorMs + duration > maxDurationMillis { break }
        timings.append(duration)
        amplitudes.append(Int(min(max(event.intensity * 255, 1), 255)))
        cursorMs += duration
    }
    return timings.count > 1 ? OfficialVibrationWaveformSpec(timings: timings, amplitudes: amplitudes) : nil
}

/// 时间线游标：seek 到目标毫秒时返回下一未触发事件，无事件时 idle。
func resolveOfficialVibrationCursorStep(events: [OfficialVibrationEvent], seekMs: Int64?, lastTriggeredIndex: Int) -> OfficialVibrationCursorStep {
    if let seek = seekMs {
        return events.contains { $0.timeMs >= seek } ? .seeked : .idle
    }
    let next = lastTriggeredIndex + 1
    if events.indices.contains(next) { return .trigger(events[next]) }
    return .idle
}