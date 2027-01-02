import Foundation

/// 上游 list/FavoriteCategoryScreen.kt 的 Swift 对照：个人收藏分类页（AndroidViewModel 承载 PersonalFavoriteRepository/BangumiRepository 分类数据；瀑布流用 LazyVerticalStaggeredGrid 与 CompatibleStaggeredGridStateSaver 跨版本状态恢复；列数按 BoxWithConstraints 与 StaggeredGridCells 计算；分页游标 FavoriteCategoryPage、条目 FavoriteCategoryItem 与类型 FavoriteSection/FavoritePgcStatus；顶部筛选用 AppAssistChip 与 AppSegmentOption/AppThemeAdaptiveTabRow 切换分区；多选勾选 AppCheckbox 与全选菜单（AppDropdownMenu + AppGlassMenuAnchor）；支持批量操作（删除/移动）、AppFloatingToolbar 批量工具条、SnackbarHostState 消息反馈；带下拉刷新 AdaptivePullToRefreshBox；封面 16:9 裁剪并显示时长/播放量/UP 名；空态与加载骨架；Miuix 非玻璃判定 LocalAppUiStyle；列表项 appCombinedClickable 支持长按进入多选）。
let FAVORITE_CATEGORY_DEFAULT_COLUMNS = 2
let FAVORITE_CATEGORY_COVER_ASPECT_RATIO: Float = 16.0 / 9.0

struct FavoriteCategoryItemSpec: Equatable {
    var id: String = ""
    var title: String = ""
    var coverUrl: String = ""
    var durationSec: Int = 0
    var ownerName: String = ""
    var section: String = ""
}

func resolveFavoriteCategoryColumnsSpec(widthDp: Float, minItemWidthDp: Float) -> Int {
    guard widthDp > 0, minItemWidthDp > 0 else { return FAVORITE_CATEGORY_DEFAULT_COLUMNS }
    return max(Int(widthDp / minItemWidthDp), 1)
}

func shouldEnterFavoriteCategorySelectionSpec(longPressed: Bool, selecting: Bool) -> Bool {
    longPressed || selecting
}

func shouldEnableFavoriteCategoryBatchDeleteSpec(selectedCount: Int, isMutating: Bool) -> Bool {
    selectedCount > 0 && !isMutating
}

func resolveFavoriteCategoryNextPageSpec(currentPage: Int, hasMore: Bool) -> Int {
    hasMore ? currentPage + 1 : currentPage
}

func shouldLoadMoreFavoriteCategorySpec(hasMore: Bool, isLoading: Bool, isLoadingMore: Bool) -> Bool {
    hasMore && !isLoading && !isLoadingMore
}

func resolveFavoriteCategoryBatchIdsSpec(selected: Set<String>) -> [String] {
    selected.sorted()
}

func shouldShowFavoriteCategoryEmptySpec(itemCount: Int, isLoading: Bool, hasError: Bool) -> Bool {
    itemCount == 0 && !isLoading && !hasError
}

func shouldShowFavoriteCategoryErrorSpec(hasError: Bool, itemCount: Int) -> Bool {
    hasError && itemCount == 0
}

func shouldRefreshFavoriteCategorySpec(isRefreshing: Bool) -> Bool {
    isRefreshing
}

func resolveFavoriteCategorySectionKeysSpec() -> [String] {
    ["VIDEO", "PUGV", "PAY", "LIVE", "COURSE"]
}

func shouldToggleFavoriteCategorySelectAllSpec(allSelected: Bool) -> Bool {
    !allSelected
}

func shouldClearFavoriteCategorySelectionOnExitSpec(selecting: Bool) -> Bool {
    selecting
}

func resolveFavoriteCategoryStaggeredStateKeySpec(tab: String) -> String {
    "favorite_category_\(tab)"
}

func shouldShowFavoriteCategoryBatchToolbarSpec(selectedCount: Int) -> Bool {
    selectedCount > 0
}

func resolveFavoriteCategorySnackbarDurationSpec() -> Int {
    4000
}

func shouldUseFavoriteCategoryCombinedClickSpec() -> Bool {
    true
}

func resolveFavoriteCategoryItemKeySpec(index: Int, itemId: String) -> String {
    "\(index):\(itemId)"
}

func shouldUpdateFavoriteCategoryCountSpec(serverTotal: Int?, itemCount: Int) -> Int {
    serverTotal ?? itemCount
}

func resolveFavoriteCategoryCoverAspectSpec() -> Float {
    FAVORITE_CATEGORY_COVER_ASPECT_RATIO
}

func shouldUseFavoriteCategoryMiuixStyleSpec(uiStyle: String) -> Bool {
    uiStyle == "MIUIX"
}

func shouldCloseFavoriteCategoryMenuOnSelectSpec() -> Bool {
    true
}

func shouldRequestFavoriteCategoryRefreshOnEnterSpec() -> Bool {
    true
}

func resolveFavoriteCategoryPgcStatusSpec(status: String) -> String {
    status == "FINISHED" ? "FINISHED" : status
}

func shouldShowFavoriteCategoryLoadingMoreSpec(isLoadingMore: Bool) -> Bool {
    isLoadingMore
}

func shouldEnableFavoriteCategoryMoveSpec(selectedCount: Int, hasFolders: Bool) -> Bool {
    selectedCount > 0 && hasFolders
}

func resolveFavoriteCategorySelectionToggleSpec(selected: Set<String>, id: String, next: Bool) -> Set<String> {
    next ? selected.union([id]) : selected.subtracting([id])
}
func shouldPreserveFavoriteCategorySelectionOnMutationFailureSpec() -> Bool {
    true
}
func shouldDismissFavoriteCategoryMenuOnOutsideSpec() -> Bool {
    true
}
func shouldShowFavoriteCategoryCountSpec(count: Int) -> Bool {
    count >= 0
}
func shouldUseFavoriteCategoryStaggeredGridSpec() -> Bool {
    true
}
func resolveFavoriteCategoryEmptyResourceSpec() -> String {
    "favorite_category_empty"
}
func shouldResetFavoriteCategoryStateOnAccountChangeSpec(accountChanged: Bool) -> Bool {
    accountChanged
}
func shouldShowFavoriteCategoryPullRefreshSpec() -> Bool {
    true
}
func shouldHandleFavoriteCategorySaverSpec() -> Bool {
    true
}
func shouldFilterFavoriteCategoryByPgcStatusSpec(hasFilter: Bool) -> Bool {
    hasFilter
}
func resolveFavoriteCategoryGridPaddingSpec() -> Float {
    8
}
func shouldShowFavoriteCategoryFloatingToolbarSpec(selecting: Bool) -> Bool {
    selecting
}
func shouldAnimateFavoriteCategoryItemSpec() -> Bool {
    true
}
func shouldDismissFavoriteCategoryToolbarAfterActionSpec() -> Bool {
    true
}
func resolveFavoriteCategorySortKeysSpec() -> [String] {
    ["DEFAULT", "VIEW", "TIME"]
}
func shouldRequestFavoriteCategoryBatchConfirmSpec(hasSelection: Bool) -> Bool {
    hasSelection
}
func shouldAllowFavoriteCategorySingleClickSpec(selecting: Bool) -> Bool {
    !selecting
}
func shouldUseFavoriteCategorySectionTabsSpec(sectionCount: Int) -> Bool {
    sectionCount > 1
}
func shouldMergeFavoriteCategoryPagesSpec(append: Bool) -> Bool {
    append
}
func resolveFavoriteCategoryEndReachedSpec(hasMore: Bool, pageSize: Int, received: Int) -> Bool {
    !hasMore || received < pageSize
}
func shouldKeepFavoriteCategoryScrollOnReloadSpec() -> Bool {
    true
}