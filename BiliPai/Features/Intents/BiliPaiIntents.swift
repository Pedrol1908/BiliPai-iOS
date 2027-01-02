import AppIntents

struct OpenBiliPaiIntent: AppIntent {
    static var title: LocalizedStringResource = "打开 BiliPai"
    static var description = IntentDescription("启动 BiliPai 原生客户端")
    func perform() async throws -> some IntentResult {
        await MainActor.run { DeepLinkRouter.shared.selectedTab = 0 }
        return .result()
    }
}

struct SearchBiliPaiIntent: AppIntent {
    static var title: LocalizedStringResource = "在 BiliPai 中搜索"
    static var description = IntentDescription("打开 BiliPai 并搜索指定关键词")
    @Parameter(title: "关键词") var keyword: String
    init() { self.keyword = "" }
    init(keyword: String) { self.keyword = keyword }
    func perform() async throws -> some IntentResult {
        let result = BiliPaiAppFunctionPolicy.parseRequest(
            functionId: BiliPaiAppFunctionPolicy.searchContentID,
            queryParam: keyword
        )
        guard case .valid(.searchContent(let query)) = result else {
            throw BiliPaiAppFunctionError.invalidArgument
        }
        await MainActor.run { DeepLinkRouter.shared.searchKeyword = resolveForwardedSearchQuery(query) }
        return .result()
    }
}

struct OpenWatchLaterIntent: AppIntent {
    static var title: LocalizedStringResource = "打开稍后再看"
    static var description = IntentDescription("在 BiliPai 中打开稍后再看列表")
    func perform() async throws -> some IntentResult {
        await MainActor.run { DeepLinkRouter.shared.showWatchLater = true }
        return .result()
    }
}

struct OpenVideoIntent: AppIntent {
    static var title: LocalizedStringResource = "打开 Bilibili 视频"
    static var description = IntentDescription("按 BV 号在 BiliPai 中打开视频详情")
    @Parameter(title: "BV 号") var bvid: String
    init() { self.bvid = "" }
    init(bvid: String) { self.bvid = bvid }
    func perform() async throws -> some IntentResult {
        let value = bvid.trimmingCharacters(in: .whitespacesAndNewlines)
        if !value.isEmpty {
            await MainActor.run { DeepLinkRouter.shared.openBVID = value }
        }
        return .result()
    }
}

struct BiliPaiShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: OpenBiliPaiIntent(),
            phrases: ["打开 \(.applicationName)"],
            shortTitle: "打开 BiliPai",
            systemImageName: "play.rectangle"
        )
        AppShortcut(
            intent: OpenWatchLaterIntent(),
            phrases: ["在 \(.applicationName) 打开稍后再看", "打开 \(.applicationName) 稍后再看"],
            shortTitle: "打开稍后再看",
            systemImageName: "clock.arrow.circlepath"
        )
    }
}