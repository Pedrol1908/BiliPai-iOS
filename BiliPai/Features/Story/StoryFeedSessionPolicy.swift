import Foundation

/// 上游 story/StoryFeedSession.kt 的 Swift 对照：故事流续播（进程内按账号隔离的单一续播快照：claim/save/clear、TTL、来源 STORY/HOME、显示 ID 与首页页号）。
enum StoryFeedSource: String, Equatable { case story = "STORY", home = "HOME" }

struct StoryFeedContinuationSpec: Equatable {
    var items: [String] = []
    var watchedKeys: [String] = []
    var source: StoryFeedSource = .story
    var nextDisplayId: Int = 1
    var nextHomePage: Int = 0
    var onlyVertical: Bool = false
}

struct StoryContinuationStoreState: Equatable {
    var accountKey: String = ""
    var revision: Int64 = 0
    var savedAtMillis: Int64 = 0
    var saved: StoryFeedContinuationSpec? = nil
}

func resolveStoryContinuationClaim(_ store: StoryContinuationStoreState, accountKey: String, nowMs: Int64, ttlMs: Int64 = 30 * 60 * 1000) -> (revision: Int64, continuation: StoryFeedContinuationSpec?) {
    guard store.accountKey == accountKey, let saved = store.saved, nowMs - store.savedAtMillis <= ttlMs, nowMs >= store.savedAtMillis else {
        return (store.revision, nil)
    }
    return (store.revision, saved)
}

func resolveStoryContinuationSave(_ store: inout StoryContinuationStoreState, accountKey: String, continuation: StoryFeedContinuationSpec, nowMs: Int64) -> StoryContinuationStoreState {
    store.accountKey = accountKey
    store.revision += 1
    store.savedAtMillis = nowMs
    store.saved = continuation
    return store
}

func resolveStoryContinuationAfterClear(_ store: inout StoryContinuationStoreState) -> StoryContinuationStoreState {
    store.saved = nil
    store.savedAtMillis = 0
    store.revision += 1
    return store
}

func shouldPersistStoryContinuationToDisk() -> Bool { false }