import Foundation

/// 上游 settings/HomeFeedSettingsSection.kt 的 Swift 对照：首页与动态设置项（搜索历史展示条数 0=不限制、推荐去重次数 0..999 且 0=关闭、冷却天数标签与 4 个开关/排序项）。
let HOME_FEED_SETTING_SEARCH_HISTORY_LIMIT = "home.search_history_visible_limit"
let HOME_FEED_SETTING_DEDUPE_MAX_IMPRESSIONS = "home.recommend_dedupe_max_impressions"
let HOME_FEED_SETTING_DEDUPE_COOLDOWN_DAYS = "home.recommend_dedupe_cooldown_days"
let HOME_FEED_SETTING_DEDUPE_SHOW_COUNT_BADGE = "home.recommend_dedupe_show_count_badge"
let HOME_FEED_SETTING_DYNAMIC_UP_VISIBILITY = "home.dynamic_up_list_visibility"
let HOME_FEED_SETTING_DYNAMIC_UP_SHOW_SELF = "home.dynamic_up_list_show_self"
let HOME_FEED_SETTING_LIVE_UNIFIED_SEARCH = "home.live_tab_unified_search"
let HOME_FEED_SETTING_DYNAMIC_UP_RED_DOT = "home.dynamic_up_update_red_dot"
let HOME_FEED_SETTING_DYNAMIC_UP_SORT_MODE = "home.dynamic_up_list_sort_mode"
let HOME_FEED_SETTING_DYNAMIC_RETURN_AUTO_REFRESH = "home.dynamic_return_auto_refresh"

func resolveSearchHistoryVisibleLimitLabel(_ limit: Int) -> String { limit <= 0 ? "不限制" : "\(limit) 条" }

func isValidRecommendDedupeMaxImpressions(_ count: Int) -> Bool { (0...999).contains(count) }

func resolveRecommendDedupeMaxImpressionsLabel(_ count: Int) -> String { count <= 0 ? "关闭" : "\(count) 次" }

func resolveRecommendDedupeCooldownDaysLabel(_ days: Int) -> String { "\(max(days, 0)) 天" }

func resolveRecommendDedupeActive(maxImpressions: Int, cooldownDays: Int) -> Bool { maxImpressions > 0 && cooldownDays > 0 }