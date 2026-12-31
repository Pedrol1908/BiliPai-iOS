import Foundation

/// 上游 PbpProgressPolicy.kt 的 Swift 对照：pbp 进度 JSON 解析、归一化、热度密度分档、本地弹幕密度与山脊采样。
struct PbpProgressData: Equatable {
    let stepSeconds: Int
    let values: [Float]
}

enum PbpRidgeDensity: Equatable {
    case quiet, normal, hot
}

struct PbpRidgeSample: Equatable {
    let fraction: Float
    let intensity: Float
    let density: PbpRidgeDensity
}

enum PbpProgressPolicy {
    static func parsePbpProgressData(_ rawJson: String) -> PbpProgressData {
        if rawJson.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return PbpProgressData(stepSeconds: 0, values: []) }
        guard let data = rawJson.data(using: .utf8), let object = try? JSONSerialization.jsonObject(with: data), let root = object as? [String: Any] else {
            return PbpProgressData(stepSeconds: 0, values: [])
        }
        let stepSeconds = max((root["step_sec"] as? NSNumber)?.intValue ?? 0, 0)
        let events = root["events"] as? [String: Any]
        let rawValues = events?["default"] as? [Any] ?? []
        let values = rawValues.compactMap { ($0 as? NSNumber)?.floatValue }
        return PbpProgressData(stepSeconds: stepSeconds, values: values)
    }

    static func normalizePbpProgressValues(_ values: [Float]) -> [Float] {
        if values.isEmpty { return [] }
        guard let peak = values.max(), peak > 0 else { return values.map { _ in 0 } }
        return values.map { min(max($0 / peak, 0), 1) }
    }

    static func resolvePbpRidgeDensity(normalizedIntensity: Float) -> PbpRidgeDensity {
        let value = min(max(normalizedIntensity, 0), 1)
        if value < 0.30 { return .quiet }
        if value < 0.70 { return .normal }
        return .hot
    }

    static func buildDanmakuDensityValues(positionsMs: [Int64], durationSeconds: Int64, stepSeconds: Int? = nil) -> [Float] {
        let step = stepSeconds ?? Int(min(max(durationSeconds / 240, 2), 10))
        if durationSeconds <= 0 || step <= 0 { return [] }
        let bucketCount = max(Int((durationSeconds + Int64(step) - 1) / Int64(step)), 1)
        var counts = [Float](repeating: 0, count: bucketCount)
        for positionMs in positionsMs {
            if positionMs < 0 { continue }
            let index = Int(positionMs / 1000 / Int64(step))
            if index < bucketCount { counts[index] += 1 }
        }
        return counts
    }

    static func buildPbpRidgeSamples(data: PbpProgressData, durationMs: Int64) -> [PbpRidgeSample] {
        if data.stepSeconds <= 0 || durationMs <= 0 || data.values.isEmpty { return [] }
        let normalized = normalizePbpProgressValues(data.values)
        let stepMs = Int64(data.stepSeconds) * 1000
        return normalized.enumerated().map { index, intensity in
            let sampleTimeMs = Int64(index) * stepMs
            let fraction = min(max(Float(sampleTimeMs) / Float(durationMs), 0), 1)
            let clampedIntensity = min(max(intensity, 0), 1)
            return PbpRidgeSample(fraction: fraction, intensity: clampedIntensity, density: resolvePbpRidgeDensity(normalizedIntensity: clampedIntensity))
        }
    }
}