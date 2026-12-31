import Foundation

/// 上游 EpisodeSortTransition.kt 的 Swift 对照：分P/合集排序切换时的位移方向（倒序 -1，其余 1）。
enum CollectionSortMode: Equatable { case ascending, descending, recent }

func resolveEpisodeSortTransitionDirection(descending: Bool) -> Int { descending ? -1 : 1 }

func resolveCollectionSortTransitionDirection(sortMode: CollectionSortMode) -> Int {
    sortMode == .descending ? -1 : 1
}