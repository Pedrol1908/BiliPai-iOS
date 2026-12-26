import AppIntents

struct OpenBiliPaiIntent: AppIntent {
    static var title: LocalizedStringResource = "打开 BiliPai"
    static var description = IntentDescription("启动 BiliPai 原生客户端")
    func perform() async throws -> some IntentResult { .result() }
}

struct SearchBiliPaiIntent: AppIntent {
    static var title: LocalizedStringResource = "在 BiliPai 中搜索"
    static var description = IntentDescription("打开 BiliPai 并搜索指定关键词")
    @Parameter(title: "关键词") var keyword: String
    init() { self.keyword = "" }
    init(keyword: String) { self.keyword = keyword }
    func perform() async throws -> some IntentResult { .result() }
}

struct BiliPaiShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: OpenBiliPaiIntent(),
            phrases: ["打开 \(.applicationName)"],
            shortTitle: "打开 BiliPai",
            systemImageName: "play.rectangle"
        )
    }
}