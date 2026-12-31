import Foundation

/// 上游 plugin/SponsorBlockCidReplacement.kt 的 Swift 对照：SponsorBlock CID 替换候选（单 P、时长匹配、非互动视频）与配置允许条件。
struct SponsorBlockCidReplacement: Equatable {
    let videoID: String
    let newCid: String
    let oldCid: String
}

struct SponsorBlockOtherPart: Equatable {
    let cid: Int64
    let videoDuration: Double

    init(cid: Int64, videoDuration: Double) {
        self.cid = cid
        self.videoDuration = videoDuration
    }
}

struct SponsorBlockPageInfo: Equatable {
    let page: Int
    let cid: Int64
    let duration: Int64
}

struct SponsorBlockViewInfo: Equatable {
    let bvid: String
    let cid: Int64
    let isInteractiveVideo: Bool
    let pages: [SponsorBlockPageInfo]
}

struct SponsorBlockReplacementConfig: Equatable {
    let dataSourceMode: String
    let communityContributionEnabled: Bool
    let serverBaseUrl: String
    let userId: String
}

private let SPONSOR_BLOCK_MAX_CID: Int64 = 9_007_199_254_740_991
let SPONSOR_BLOCK_MINIMUM_REPORT_INTERVAL_MS: Int64 = 3 * 60_000
let SPONSOR_BLOCK_TEMPORARY_COOLDOWN_MS: Int64 = 10 * 60_000
let SPONSOR_BLOCK_TERMINAL_COOLDOWN_MS: Int64 = 24 * 60 * 60_000
let SPONSOR_BLOCK_MAX_SAVED_PAIRS = 200

func findSponsorBlockCidReplacements(info: SponsorBlockViewInfo, playerDurationMs: Int64, otherParts: [SponsorBlockOtherPart]) -> [SponsorBlockCidReplacement] {
    guard info.pages.count == 1, let page = info.pages.first else { return [] }
    let bvidValid = info.bvid.range(of: "^BV1[a-zA-Z0-9]{9}$", options: .regularExpression) != nil
    if !bvidValid || info.cid < 1 || info.cid > SPONSOR_BLOCK_MAX_CID || info.isInteractiveVideo { return [] }
    if page.page != 1 || page.cid != info.cid || page.duration < 60 || page.duration > 7200 { return [] }
    if playerDurationMs <= 0 || abs(Double(playerDurationMs) / 1000.0 - Double(page.duration)) >= 1 { return [] }
    var grouped: [Int64: [SponsorBlockOtherPart]] = [:]
    for part in otherParts { grouped[part.cid, default: []].append(part) }
    let validCids = grouped.filter { cid, segments in
        cid != info.cid && cid >= 1 && cid <= SPONSOR_BLOCK_MAX_CID && segments.allSatisfy { abs($0.videoDuration - Double(page.duration)) < 1 }
    }.keys.sorted(by: >)
    return validCids.map { SponsorBlockCidReplacement(videoID: info.bvid, newCid: String($0), oldCid: String(info.cid)) }
}

func sponsorBlockAllowsCidReplacement(_ config: SponsorBlockReplacementConfig) -> Bool {
    if config.dataSourceMode == "LOCAL_ONLY" || !config.communityContributionEnabled { return false }
    if !config.serverBaseUrl.hasPrefix("https://") { return false }
    if config.userId.count < 1 || config.userId.count > 256 { return false }
    return config.userId.unicodeScalars.allSatisfy { $0.value >= 0x21 && $0.value <= 0x7E }
}

func sponsorBlockCidReplacementPairKey(scope: String, candidate: SponsorBlockCidReplacement) -> String {
    [scope, candidate.videoID, candidate.oldCid, candidate.newCid].joined(separator: ":")
}

func sponsorBlockCooldownScope(serverBaseUrl: String, publicUserId: String) -> String {
    serverBaseUrl + "\n" + publicUserId
}