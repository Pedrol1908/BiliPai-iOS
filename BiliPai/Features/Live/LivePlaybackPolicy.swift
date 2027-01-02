import Foundation

/// 上游 live/LivePlaybackPolicy.kt 的 Swift 对照：直播画质档映射、源候选排序、错误恢复、切源与首帧超时/小窗/最快线路选择。
let LIVE_FIRST_FRAME_TIMEOUT_MS: Int64 = 7_000
let LIVE_PLAYBACK_MIN_SPEED: Float = 1.0
let LIVE_PLAYBACK_MAX_SPEED: Float = 1.0

struct LiveQuality: Equatable {
    var qn: Int
    var desc: String
}

struct LivePlaybackCandidate: Equatable {
    var protocolName: String
    var formatName: String
    var codecName: String
    var urls: [String]
    var currentQuality: Int
    var qualityList: [LiveQuality]
}

struct ResolvedLivePlayback: Equatable {
    var requestedQuality: Int
    var candidates: [LivePlaybackCandidate]

    var primaryUrl: String? { candidates.first?.urls.first }
    var currentQuality: Int { candidates.first?.currentQuality ?? requestedQuality }
    var qualityList: [LiveQuality] { candidates.first?.qualityList ?? [] }
}

enum LiveAdvanceResult: Equatable {
    case nextSource(candidateIndex: Int, urlIndex: Int, playUrl: String)
    case reloadCurrentQuality(qualityQn: Int)
}

enum LivePlaybackErrorRecovery: Equatable {
    case seekToLiveEdge, tryNextSource, none
}

/// 对应 Media3/ExoPlayer 常用错误码（用于纯策略判定）。
enum LivePlaybackErrorCode {
    static let behindLiveWindow = 1002
    static let ioBadHttpStatus = 2004
    static let ioNetworkConnectionFailed = 2001
    static let ioNetworkConnectionTimeout = 2002
    static let ioUnspecified = 2000
    static let decodingFailed = 3001
    static let decoderInitFailed = 3002
    static let audioTrackInitFailed = 4001
    static let audioTrackWriteFailed = 4002
}

func resolveLivePlaybackErrorRecovery(errorCode: Int, httpResponseCode: Int?) -> LivePlaybackErrorRecovery {
    if errorCode == LivePlaybackErrorCode.behindLiveWindow { return .seekToLiveEdge }
    if let http = httpResponseCode, [403, 404, 412, 500, 502, 503, 504].contains(http) { return .tryNextSource }
    let retryableCodes = [LivePlaybackErrorCode.ioBadHttpStatus, LivePlaybackErrorCode.ioNetworkConnectionFailed, LivePlaybackErrorCode.ioNetworkConnectionTimeout, LivePlaybackErrorCode.ioUnspecified, LivePlaybackErrorCode.decodingFailed, LivePlaybackErrorCode.decoderInitFailed, LivePlaybackErrorCode.audioTrackInitFailed, LivePlaybackErrorCode.audioTrackWriteFailed]
    return retryableCodes.contains(errorCode) ? .tryNextSource : .none
}

func shouldRecoverUnexpectedLiveEnd(playbackState: String, playWhenReady: Bool, isRoomLive: Bool, isMiniLiveMode: Bool) -> Bool {
    playbackState == "ended" && playWhenReady && isRoomLive && !isMiniLiveMode
}

func shouldAutoExitLiveFullscreenOnEnded(playbackState: String, autoExitFullscreenEnabled: Bool, isRoomConfirmedEnded: Bool, fullscreenRequested: Bool) -> Bool {
    playbackState == "ended" && autoExitFullscreenEnabled && isRoomConfirmedEnded && fullscreenRequested
}

/// Maps the app's Wi-Fi/mobile video-quality preference to a live-room quality tier.
func resolveLiveDefaultQualityQn(videoQualityId: Int) -> Int {
    if videoQualityId >= 80 { return 400 }
    if videoQualityId >= 64 { return 250 }
    if videoQualityId >= 32 { return 150 }
    return 80
}

struct LiveCodecInput: Equatable {
    var codecName: String = ""
    var currentQn: Int = 0
    var acceptQn: [Int] = []
    var urlInfos: [(host: String, extra: String)] = []
    var baseUrl: String = ""

    static func == (lhs: LiveCodecInput, rhs: LiveCodecInput) -> Bool {
        lhs.codecName == rhs.codecName && lhs.currentQn == rhs.currentQn && lhs.acceptQn == rhs.acceptQn && lhs.baseUrl == rhs.baseUrl && lhs.urlInfos.map { $0.host + "|" + $0.extra } == rhs.urlInfos.map { $0.host + "|" + $0.extra }
    }
}

struct LiveFormatInput: Equatable {
    var formatName: String = ""
    var codecs: [LiveCodecInput] = []
}

struct LiveStreamInput: Equatable {
    var protocolName: String = ""
    var formats: [LiveFormatInput] = []
}

struct LivePlayUrlDataInput: Equatable {
    var qualityDescriptions: [LiveQuality] = []
    var currentQuality: Int = 0
    var streams: [LiveStreamInput] = []
    var durlUrls: [String] = []
}

private let livePreferredQualityOptions: [(Int, String)] = [(400, "蓝光"), (250, "超清"), (150, "高清"), (80, "流畅")]

private func resolveLiveQualityList(codec: LiveCodecInput, qualities: [LiveQuality]) -> [LiveQuality] {
    let acceptQn = codec.acceptQn.filter { $0 > 0 }
    if !acceptQn.isEmpty {
        var seen = Set<Int>()
        return acceptQn.compactMap { qn in
            guard seen.insert(qn).inserted else { return nil }
            let desc = qualities.first(where: { $0.qn == qn })?.desc
            let fallback = livePreferredQualityOptions.first(where: { $0.0 == qn })?.1
            let resolved = (desc?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false) ? desc! : (fallback ?? String(qn))
            return LiveQuality(qn: qn, desc: resolved)
        }
    }
    return qualities
}

private func streamProtocolPriority(_ name: String) -> Int { name == "http_hls" ? 0 : (name == "http_stream" ? 1 : 2) }
private func streamFormatPriority(_ name: String) -> Int { name == "fmp4" ? 0 : (name == "ts" ? 1 : (name == "flv" ? 2 : 3)) }
private func streamCodecPriority(_ name: String) -> Int { name == "avc" ? 0 : (name == "hevc" ? 1 : 2) }

func resolveLivePlayback(data: LivePlayUrlDataInput, requestedQn: Int) -> ResolvedLivePlayback? {
    var seenQn = Set<Int>()
    var qualities: [LiveQuality] = []
    for quality in data.qualityDescriptions where quality.qn > 0 && seenQn.insert(quality.qn).inserted { qualities.append(quality) }
    var candidates: [LivePlaybackCandidate] = []
    for stream in data.streams {
        for format in stream.formats {
            for codec in format.codecs {
                var urls: [String] = []
                var seenUrl = Set<String>()
                for info in codec.urlInfos {
                    if info.host.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || codec.baseUrl.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { continue }
                    let url = info.host + codec.baseUrl + info.extra
                    if seenUrl.insert(url).inserted { urls.append(url) }
                }
                if urls.isEmpty { continue }
                let currentQuality = codec.currentQn > 0 ? codec.currentQn : (data.currentQuality > 0 ? data.currentQuality : requestedQn)
                candidates.append(LivePlaybackCandidate(protocolName: stream.protocolName, formatName: format.formatName, codecName: codec.codecName, urls: urls, currentQuality: currentQuality, qualityList: resolveLiveQualityList(codec: codec, qualities: qualities)))
            }
        }
    }
    candidates.sort { a, b in
        let pa = streamProtocolPriority(a.protocolName), pb = streamProtocolPriority(b.protocolName)
        if pa != pb { return pa < pb }
        let fa = streamFormatPriority(a.formatName), fb = streamFormatPriority(b.formatName)
        if fa != fb { return fa < fb }
        return streamCodecPriority(a.codecName) < streamCodecPriority(b.codecName)
    }
    if candidates.isEmpty {
        var seen = Set<String>()
        let urls = data.durlUrls.filter { !$0.isEmpty && seen.insert($0).inserted }
        if urls.isEmpty { return nil }
        return ResolvedLivePlayback(requestedQuality: requestedQn, candidates: [LivePlaybackCandidate(protocolName: "http_stream", formatName: "flv", codecName: "", urls: urls, currentQuality: data.currentQuality > 0 ? data.currentQuality : requestedQn, qualityList: qualities)])
    }
    return ResolvedLivePlayback(requestedQuality: requestedQn, candidates: candidates)
}

func advanceLivePlayback(resolved: ResolvedLivePlayback, candidateIndex: Int, urlIndex: Int, isHostCooling: (String) -> Bool = { _ in false }) -> LiveAdvanceResult {
    guard let candidate = resolved.candidates.indices.contains(candidateIndex) ? resolved.candidates[candidateIndex] : nil else {
        return .reloadCurrentQuality(qualityQn: resolved.requestedQuality)
    }
    let remainingIndices = Array((urlIndex + 1)..<candidate.urls.count)
    let preferred = remainingIndices.first(where: { !isHostCooling(candidate.urls[$0]) }) ?? remainingIndices.first
    if let preferred = preferred {
        return .nextSource(candidateIndex: candidateIndex, urlIndex: preferred, playUrl: candidate.urls[preferred])
    }
    let nextCandidateIndex = candidateIndex + 1
    if resolved.candidates.indices.contains(nextCandidateIndex) {
        let nextCandidate = resolved.candidates[nextCandidateIndex]
        let nextUrlIndex = nextCandidate.urls.indices.first(where: { !isHostCooling(nextCandidate.urls[$0]) }) ?? 0
        return .nextSource(candidateIndex: nextCandidateIndex, urlIndex: nextUrlIndex, playUrl: nextCandidate.urls[nextUrlIndex])
    }
    return .reloadCurrentQuality(qualityQn: resolved.requestedQuality)
}

/// 只记忆协议、格式与编码；房间地址和签名不进入设置。
func resolveLivePreferredCandidateIndex(candidates: [LivePlaybackCandidate], preference: String?) -> Int {
    guard let names = preference?.split(separator: "|").map(String.init), names.count == 3 else { return 0 }
    let (protocolName, formatName, codecName) = (names[0], names[1], names[2])
    guard let protocolIndex = candidates.firstIndex(where: { $0.protocolName == protocolName }) else { return 0 }
    guard let formatIndex = candidates.firstIndex(where: { $0.protocolName == protocolName && $0.formatName == formatName }) else { return protocolIndex }
    if let codecIndex = candidates.firstIndex(where: { $0.protocolName == protocolName && $0.formatName == formatName && $0.codecName == codecName }) { return codecIndex }
    return formatIndex
}

func hasAlternativeLivePlaybackSource(resolved: ResolvedLivePlayback?, candidateIndex: Int, urlIndex: Int, fallbackUrlCount: Int) -> Bool {
    if let resolved = resolved, case .nextSource = advanceLivePlayback(resolved: resolved, candidateIndex: candidateIndex, urlIndex: urlIndex) { return true }
    return resolved == nil && urlIndex + 1 < fallbackUrlCount
}

func shouldScheduleLiveFirstFrameTimeout(playUrl: String?, playWhenReady: Bool, hasPlaybackReady: Bool, hasAlternativeSource: Bool) -> Bool {
    guard let url = playUrl, !url.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return false }
    return playWhenReady && !hasPlaybackReady && hasAlternativeSource
}

/// 自动小窗只接管仍有播放意图的有效直播，退出即停开关优先。
func shouldAutoEnterLiveMiniPlayer(enabled: Bool, isActive: Bool, isMatchingLiveRoom: Bool, playWhenReady: Bool, playbackState: String, stopPlaybackOnExit: Bool) -> Bool {
    enabled && isActive && isMatchingLiveRoom && playWhenReady && !stopPlaybackOnExit && (playbackState == "ready" || playbackState == "buffering")
}

struct LiveHostProbeResult: Equatable {
    var reachable: Bool
    var latencyMs: Int64?
}

struct LiveFastestProbedTarget: Equatable {
    var candidateIndex: Int
    var urlIndex: Int
    var latencyMs: Int64
}

func extractLiveHost(_ url: String) -> String {
    guard let schemeRange = url.range(of: "://") else { return url }
    let remainder = url[schemeRange.upperBound...]
    let end = remainder.firstIndex(where: { $0 == "/" || $0 == "?" || $0 == "#" }) ?? remainder.endIndex
    return String(remainder[..<end])
}

/// 从探测结果中选择实际切换目标：优先当前协议/格式候选内延迟最低的可达线路，否则回退其余候选。
func resolveFastestProbedLiveTarget(candidates: [LivePlaybackCandidate], activeCandidateIndex: Int, probes: [String: LiveHostProbeResult]) -> LiveFastestProbedTarget? {
    if candidates.isEmpty || probes.isEmpty { return nil }
    var order: [(Int, LivePlaybackCandidate)] = []
    if candidates.indices.contains(activeCandidateIndex) { order.append((activeCandidateIndex, candidates[activeCandidateIndex])) }
    for (idx, candidate) in candidates.enumerated() where idx != activeCandidateIndex { order.append((idx, candidate)) }
    var best: LiveFastestProbedTarget? = nil
    for (candIdx, candidate) in order {
        for (urlIdx, url) in candidate.urls.enumerated() {
            guard let probe = probes[extractLiveHost(url)], probe.reachable, let latency = probe.latencyMs else { continue }
            if best == nil || latency < best!.latencyMs { best = LiveFastestProbedTarget(candidateIndex: candIdx, urlIndex: urlIdx, latencyMs: latency) }
        }
        if candIdx == activeCandidateIndex && best != nil { break }
    }
    return best
}