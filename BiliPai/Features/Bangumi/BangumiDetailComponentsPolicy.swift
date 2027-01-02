import Foundation

/// 上游 bangumi/ui/detail/BangumiDetailComponents.kt 的 Swift 对照：番剧详情组件（每集观看进度查询：bvid 为空且 id<=0 或时长<=0 返回 nil，位置>0 时返回 clamp(位置/时长,0,1)；头部最小高 320dp、封面经 fixImageUrl 并以 0.3→0.8 黑色竖向渐变遮罩、信息区底部对齐且内边距 16dp；封面 120dp 宽 0.75 比例裁圆角容器；标题 titleLarge 粗体白、评分行 16dp 星标 +4dp 间距 + 一位小数分数 + w12_pgm_score_users_fmt、更新 desc 白 0.7、统计 w12_pgm_detail_stats_fmt；追番按钮：已关注走描边强调色含 18dp 对勾与 w12_pgm_followed_anime，未关注走填充按钮含 18dp 加号与 w12_pgm_follow_anime，图标与文字 4dp 间距；季度选择器仅在季数 >1 时显示，标题 w12_pgm_related_seasons 内边距 16/8，横向列表内边距 16、间距 8、键 seasonId、当前季点击无效）。
let BANGUMI_EPISODE_PROGRESS_MIN_POSITION_MS: Int64 = 0
let BANGUMI_DETAIL_HEADER_MIN_HEIGHT_DP: Float = 320
let BANGUMI_DETAIL_HEADER_PADDING_DP: Float = 16
let BANGUMI_DETAIL_COVER_WIDTH_DP: Float = 120
let BANGUMI_DETAIL_COVER_ASPECT_RATIO: Float = 0.75
let BANGUMI_DETAIL_COVER_SPACING_DP: Float = 16
let BANGUMI_DETAIL_TITLE_SPACING_DP: Float = 8
let BANGUMI_DETAIL_META_SPACING_DP: Float = 4
let BANGUMI_DETAIL_SCRIM_TOP_ALPHA: Float = 0.3
let BANGUMI_DETAIL_SCRIM_BOTTOM_ALPHA: Float = 0.8
let BANGUMI_RATING_ICON_DP: Float = 16
let BANGUMI_RATING_ICON_GAP_DP: Float = 4
let BANGUMI_RATING_TEXT_ALPHA: Float = 0.7
let BANGUMI_FOLLOW_ICON_DP: Float = 18
let BANGUMI_FOLLOW_ICON_GAP_DP: Float = 4
let BANGUMI_FOLLOW_BORDER_WIDTH_DP: Float = 1
let BANGUMI_SEASON_TITLE_PADDING_H_DP: Float = 16
let BANGUMI_SEASON_TITLE_PADDING_V_DP: Float = 8
let BANGUMI_SEASON_ROW_PADDING_H_DP: Float = 16
let BANGUMI_SEASON_ROW_SPACING_DP: Float = 8
let BANGUMI_DETAIL_STATS_FMT = "w12_pgm_detail_stats_fmt"
let BANGUMI_DETAIL_SCORE_USERS_FMT = "w12_pgm_score_users_fmt"
let BANGUMI_DETAIL_FOLLOWED_RESOURCE = "w12_pgm_followed_anime"
let BANGUMI_DETAIL_FOLLOW_RESOURCE = "w12_pgm_follow_anime"
let BANGUMI_DETAIL_SEASONS_RESOURCE = "w12_pgm_related_seasons"

func resolveBangumiEpisodeProgressFractionSpec(bvid: String, episodeId: Int64, durationMs: Int64, positionMs: Int64) -> Float? {
    if (bvid.trimmingCharacters(in: .whitespaces).isEmpty && episodeId <= 0) || durationMs <= 0 { return nil }
    guard positionMs > 0 else { return nil }
    let fraction = Float(positionMs) / Float(durationMs)
    return min(max(fraction, 0), 1)
}

func shouldShowBangumiRatingSpec(score: Float) -> Bool {
    score > 0
}

func resolveBangumiRatingTextSpec(score: Float) -> String {
    String(format: "%.1f", score)
}

func resolveBangumiFollowButtonKindSpec(isFollowing: Bool) -> String {
    isFollowing ? "outlined" : "filled"
}

func resolveBangumiFollowLabelResourceSpec(isFollowing: Bool) -> String {
    isFollowing ? BANGUMI_DETAIL_FOLLOWED_RESOURCE : BANGUMI_DETAIL_FOLLOW_RESOURCE
}

func shouldShowBangumiSeasonSelectorSpec(seasonCount: Int) -> Bool {
    seasonCount > 1
}

func shouldHandleBangumiSeasonClickSpec(seasonId: Int64, currentSeasonId: Int64) -> Bool {
    seasonId != currentSeasonId
}

func resolveBangumiDetailScrimAlphasSpec() -> (top: Float, bottom: Float) {
    (BANGUMI_DETAIL_SCRIM_TOP_ALPHA, BANGUMI_DETAIL_SCRIM_BOTTOM_ALPHA)
}

func resolveBangumiDetailSubtitleAlphaSpec() -> Float {
    BANGUMI_RATING_TEXT_ALPHA
}

func resolveBangumiDetailCoverHeightDpSpec(width: Float) -> Float {
    width / BANGUMI_DETAIL_COVER_ASPECT_RATIO
}

func resolveBangumiEpisodeProgressKeySpec(episodeId: Int64, bvid: String, cid: Int64) -> String {
    "\(episodeId)|\(bvid)|\(cid)"
}