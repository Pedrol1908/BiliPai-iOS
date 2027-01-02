import Foundation

/// 上游 audio/lyrics/LyricsRepository.kt 的 Swift 对照：歌词仓库加载链（单源 5000ms、总体 6000ms 超时；强制刷新跳过缓存；缓存命中且与查询匹配直接返回；本地歌词非空优先并继承缓存 offset、写 now 为 fetchedAt；B 站 SPL 歌词非空解析成功即缓存返回；否则总超时内自动检索并排序，过滤低于 LYRIC_MATCH_MINIMUM_SCORE、按前 5 候选逐个取抓取，全部源无完成且存在 provider 判 Failed、无候选 NotFound、全部抓取失败 Failed、抓到解析出非空行复制 remoteId/now/缓存 offset/匹配元数据并缓存；手动 select 命中 provider 缺失 NotFound、抓取失败 Failed、行空 NotFound、成功标 manuallySelected 并缓存）。
let LYRIC_PROVIDER_TIMEOUT_MS: Int64 = 5000
let LYRIC_TOTAL_TIMEOUT_MS: Int64 = 6000
let LYRIC_MAX_FETCH_CANDIDATES = 5

enum LyricsRepositorySourceSpec: String {
    case bilibili = "BILIBILI"
}

struct RawLyricsSpec: Equatable {
    let primary: String
    var translation: String? = nil
    var romanization: String? = nil
}

struct LyricsRepositoryCandidateSpec: Equatable {
    let source: String
    let remoteId: String
    let title: String
}

enum LyricsLoadResultSpec: Equatable {
    case found(documentId: String)
    case notFound
    case failed
}

func shouldReadLyricCacheSpec(forceRefresh: Bool) -> Bool {
    !forceRefresh
}

func resolveLyricLocalPreferenceSpec(localHasLines: Bool) -> Bool {
    localHasLines
}

func resolveLyricLocalOffsetSpec(localOffsetMs: Int64, cachedOffsetMs: Int64?) -> Int64 {
    cachedOffsetMs ?? localOffsetMs
}

func resolveLyricBilibiliUsableSpec(rawIsNotBlank: Bool, parsedLineCount: Int) -> Bool {
    rawIsNotBlank && parsedLineCount > 0
}

func resolveLyricAllProvidersFailedSpec(completedProviderCount: Int, providerCount: Int) -> Bool {
    completedProviderCount == 0 && providerCount > 0
}

func filterLyricCandidatesSpec(scores: [(String, Int)], minimumScore: Int) -> [String] {
    scores.filter { $0.1 >= minimumScore }.sorted { $0.1 > $1.1 }.map { $0.0 }
}

func resolveLyricFetchCandidateLimitSpec(candidateCount: Int) -> Int {
    min(candidateCount, LYRIC_MAX_FETCH_CANDIDATES)
}

func resolveLyricAttemptFinalResultSpec(fetchFailed: Bool) -> LyricsLoadResultSpec {
    fetchFailed ? .failed : .notFound
}

func resolveLyricRemoteOffsetSpec(cachedOffsetMs: Int64?) -> Int64 {
    cachedOffsetMs ?? 0
}

func resolveLyricSelectProviderMissingSpec() -> LyricsLoadResultSpec {
    .notFound
}

func resolveLyricSelectFetchFailedSpec() -> LyricsLoadResultSpec {
    .failed
}

func resolveLyricSelectEmptyLinesSpec() -> LyricsLoadResultSpec {
    .notFound
}

func shouldCacheLyricAttemptSpec(_ attempt: LyricsLoadResultSpec) -> Bool {
    if case .found = attempt { return true }
    return false
}

func resolveLyricTimeoutFailureSpec(_ attempt: LyricsLoadResultSpec?) -> LyricsLoadResultSpec {
    attempt ?? .failed
}

func resolveLyricSearchTimeoutFallbackSpec() -> [String] {
    []
}