import Foundation

/// 上游 download/DownloadTelemetry.kt 的 Swift 对照：下载阶段/结果/失败原因分类与采集代际记录。
enum DownloadStage: String, Equatable, CaseIterable {
    case streamResolution, streamRefresh, queue, scheduling, foreground, preparation, videoTransfer, audioTransfer, cdnFallback, trackIntegrity, mux, export, complete
}

enum DownloadOutcome: String, Equatable {
    case accepted, duplicate, started, completed, failed, retry, paused, cancelled, interrupted
}

enum DownloadFailureReason: String, Equatable {
    case http, network, integrity, io, permission, unavailable, other
}

struct DownloadFailureSignal: Equatable {
    var httpStatus: Int? = nil
    var isNetworkRetryable: Bool = false
    var isSecurity: Bool = false
    var isIntegrity: Bool = false
    var isIO: Bool = false
    var isStreamUnavailable: Bool = false
    var hasError: Bool = false
}

func classifyDownloadFailure(signal: DownloadFailureSignal, unavailable: Bool) -> DownloadFailureReason? {
    if signal.httpStatus != nil { return .http }
    if signal.isNetworkRetryable { return .network }
    if signal.isSecurity { return .permission }
    if signal.isIntegrity { return .integrity }
    if signal.isIO { return .io }
    if unavailable || signal.isStreamUnavailable { return .unavailable }
    if signal.hasError { return .other }
    return nil
}

struct DownloadTelemetryEvent: Equatable {
    let collectionGeneration: Int
    let stage: DownloadStage
    let outcome: DownloadOutcome
    let attempt: Int?
    let reason: DownloadFailureReason?
    let httpStatus: Int?
}

final class DownloadTelemetry {
    private let collectionGeneration: Int?
    private let sink: (DownloadTelemetryEvent) -> Void

    init(collectionGeneration: Int?, collectionEnabled: Bool, sink: @escaping (DownloadTelemetryEvent) -> Void) {
        self.collectionGeneration = collectionEnabled ? collectionGeneration : nil
        self.sink = sink
    }

    func record(stage: DownloadStage, outcome: DownloadOutcome, signal: DownloadFailureSignal? = nil, unavailable: Bool = false, attempt: Int? = nil) {
        guard let generation = collectionGeneration else { return }
        let resolvedSignal = signal ?? DownloadFailureSignal()
        let reason = classifyDownloadFailure(signal: resolvedSignal, unavailable: unavailable)
        sink(DownloadTelemetryEvent(collectionGeneration: generation, stage: stage, outcome: outcome, attempt: attempt, reason: reason, httpStatus: resolvedSignal.httpStatus))
    }
}

func observeDownloadStreamResolution<T>(telemetry: DownloadTelemetry, resolve: () async throws -> T?) async throws -> T? {
    do {
        let stream = try await resolve()
        telemetry.record(stage: .streamResolution, outcome: stream == nil ? .failed : .completed, unavailable: stream == nil)
        return stream
    } catch is CancellationError {
        throw CancellationError()
    } catch {
        telemetry.record(stage: .streamResolution, outcome: .failed, signal: DownloadFailureSignal(hasError: true))
        throw error
    }
}