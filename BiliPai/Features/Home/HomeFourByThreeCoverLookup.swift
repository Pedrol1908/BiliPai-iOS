import Foundation

/// 上游 HomeFourByThreeCoverLookup.kt 的 Swift 对照：4:3 档按需取官方 cover43 的状态/占位/预取与个人卡封面。
enum Official43CoverState: Equatable {
    case notNeeded, loading, ready(String), unavailable
}

struct HomeFourByThreeVideo: Equatable {
    var aid: Int64 = 0
    var bvid: String = ""
    var pic: String = ""
    var pic43: String = ""
}

enum HomeFourByThreeCoverLookup {
    static func withOfficial43CoverState(_ video: HomeFourByThreeVideo, state: Official43CoverState) -> HomeFourByThreeVideo {
        var updated = video
        switch state {
        case .ready(let url): if video.pic43.isEmpty { updated.pic43 = url }
        case .loading: if video.pic43.isEmpty { updated.pic = "" }
        default: break
        }
        return updated
    }

    static func resolvePreloadOfficial43Video(_ video: HomeFourByThreeVideo, requestSpec: HomeCoverRequestSpec, cacheLookup: (Int64, String) -> String?, prefetch: (HomeFourByThreeVideo) -> Void) -> HomeFourByThreeVideo {
        if !requestSpec.preferOfficial43Cover || !video.pic43.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return video }
        guard video.aid > 0 || !video.bvid.isEmpty else { return video }
        if let cached = cacheLookup(video.aid, video.bvid) {
            var updated = video; updated.pic43 = cached; return updated
        }
        prefetch(video)
        var updated = video; updated.pic = ""; return updated
    }

    static func resolvePersonalCardCoverUrl(video: HomeFourByThreeVideo, aspectRatio: Float, cacheLookup: (Int64, String) -> String?, prefetch: (HomeFourByThreeVideo) -> Void) -> String {
        let preferOfficial43 = HomeCoverRequestPolicy.isOfficialFourByThreeCoverRatio(aspectRatio)
        let requestSpec = HomeCoverRequestSpec(widthPx: 0, heightPx: 0, preferOfficial43Cover: preferOfficial43)
        let state: Official43CoverState
        if preferOfficial43 && video.pic43.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, video.aid > 0 || !video.bvid.isEmpty, let cached = cacheLookup(video.aid, video.bvid) {
            state = .ready(cached)
        } else if preferOfficial43 && video.pic43.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && (video.aid > 0 || !video.bvid.isEmpty) {
            prefetch(video)
            state = .loading
        } else { state = .notNeeded }
        let cover = withOfficial43CoverState(video, state: state)
        if preferOfficial43 { return !cover.pic43.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? cover.pic43 : cover.pic }
        return cover.pic
    }
}