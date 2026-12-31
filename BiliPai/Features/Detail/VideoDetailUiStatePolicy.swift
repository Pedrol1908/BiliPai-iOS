import Foundation

/// 上游 video/viewmodel/VideoDetailUiState.kt 的 Swift 对照：同一稿件/分 P 复用正文快照、新请求保留内容与分 P CID 选中判定。
struct VideoDetailPageRef: Equatable {
    let cid: Int64
}

struct VideoDetailInfoModel: Equatable {
    var bvid: String
    var cid: Int64
    var pages: [VideoDetailPageRef]
}

struct VideoDetailPlaybackSuccess: Equatable {
    let info: VideoDetailInfoModel
    let relatedCount: Int
    let relatedLoadState: String
    let isLoggedIn: Bool
    let isVip: Bool
    let videoDurationMs: Int64
}

struct VideoDetailUiStateModel: Equatable {
    var requestBvid: String = ""
    var requestCid: Int64 = 0
    var requestToken: Int64 = 0
    var info: VideoDetailInfoModel? = nil
    var relatedCount: Int = 0
    var relatedLoadState: String = "LOADING"
    var isLoggedIn: Bool = false
    var isVip: Bool = false
}

func resolveVideoDetailContentSnapshot(state: VideoDetailUiStateModel, playbackState: VideoDetailPlaybackSuccess?, bvid: String, cid: Int64) -> VideoDetailPlaybackSuccess? {
    if let playback = playbackState {
        let matchesVideo = playback.info.bvid == bvid || (state.requestBvid == bvid && state.info?.bvid == playback.info.bvid)
        let matchesCid = cid <= 0 || playback.info.cid == cid
        if matchesVideo && matchesCid { return playback }
    }
    if state.requestBvid != bvid { return nil }
    guard var detail = state.info else { return nil }
    if cid > 0 && detail.pages.contains(where: { $0.cid == cid }) {
        detail.cid = cid
    } else if cid > 0 && state.requestCid != cid && detail.cid != cid {
        return nil
    }
    return VideoDetailPlaybackSuccess(info: detail, relatedCount: state.relatedCount, relatedLoadState: state.relatedLoadState, isLoggedIn: state.isLoggedIn, isVip: state.isVip, videoDurationMs: 0)
}

func forNewVideoDetailRequest(state: VideoDetailUiStateModel, bvid: String, cid: Int64, token: Int64, playbackState: VideoDetailPlaybackSuccess?) -> VideoDetailUiStateModel {
    let content = resolveVideoDetailContentSnapshot(state: state, playbackState: playbackState, bvid: bvid, cid: cid)
    return VideoDetailUiStateModel(
        requestBvid: bvid,
        requestCid: cid,
        requestToken: token,
        info: content?.info,
        relatedCount: content?.relatedCount ?? 0,
        relatedLoadState: content?.relatedLoadState ?? "LOADING",
        isLoggedIn: content?.isLoggedIn ?? false,
        isVip: content?.isVip ?? false
    )
}