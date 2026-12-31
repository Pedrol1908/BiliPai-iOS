import SwiftUI

@MainActor
final class EsportsModel: ObservableObject {
    @Published private(set) var games: [EsportsGame] = []
    @Published var selectedGameID = 0
    @Published private(set) var contests: [EsportsContest] = []
    @Published private(set) var seasons: [EsportsSeasonInfo] = []
    @Published private(set) var loading = false
    @Published private(set) var errorMessage: String?
    private let api: BiliAPI

    init(api: BiliAPI) { self.api = api }

    func load() async {
        loading = true
        errorMessage = nil
        do {
            if games.isEmpty {
                games = try await api.esportsGames()
                if selectedGameID == 0 { selectedGameID = games.first?.id?.value ?? 0 }
            }
            let now = Int(Date().timeIntervalSince1970)
            let data = try await api.esportsSchedule(gameID: selectedGameID, startTime: now - 30 * 86400, endTime: now + 30 * 86400)
            contests = data.contests ?? []
            seasons = (try? await api.esportsSeasons(gameID: selectedGameID)) ?? []
        } catch { errorMessage = error.localizedDescription }
        loading = false
    }

    func selectGame(_ id: Int) async {
        guard id != selectedGameID else { return }
        selectedGameID = id
        await load()
    }
}

/// 电竞赛事赛程（适配上游 feature/matchinfo 与 feature/live 的 LiveMatch 系列）
struct EsportsScreen: View {
    let api: BiliAPI
    let vault: CredentialVault
    @StateObject private var model: EsportsModel
    @State private var selectedContest: EsportsContest?
    @State private var selectedSeason: EsportsSeasonInfo?

    init(api: BiliAPI, vault: CredentialVault) {
        self.api = api
        self.vault = vault
        _model = StateObject(wrappedValue: EsportsModel(api: api))
    }

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 14) {
                gameChips
                if !model.seasons.isEmpty { seasonChips }
                if let error = model.errorMessage {
                    FeedStateView(message: error) { Task { await model.load() } }
                } else if model.contests.isEmpty && !model.loading {
                    FeedStateView(message: "近 30 天暂无该游戏的赛事", retry: nil)
                } else {
                    ForEach(model.contests) { contest in
                        Button { selectedContest = contest } label: { contestCard(contest) }
                            .buttonStyle(.plain)
                    }
                }
            }
            .padding(14)
        }
        .navigationTitle("赛事")
        .navigationBarTitleDisplayMode(.inline)
        .refreshable { await model.load() }
        .task { if model.contests.isEmpty { await model.load() } }
        .overlay { if model.loading && model.contests.isEmpty { ProgressView().tint(BiliPalette.rose) } }
        .sheet(item: $selectedContest) { contest in
            MatchDetailSheet(contest: contest, api: api, vault: vault)
        }
        .sheet(item: $selectedSeason) { season in
            SeasonDetailSheet(season: season, api: api)
        }
    }

    private var seasonChips: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("赛季积分榜").font(.caption.weight(.semibold)).foregroundStyle(.secondary)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(model.seasons) { season in
                        Button { selectedSeason = season } label: {
                            HStack(spacing: 5) {
                                Image(systemName: "trophy").font(.caption2)
                                Text(season.title ?? "赛季").font(.caption).lineLimit(1)
                            }
                            .foregroundStyle(.primary)
                            .padding(.horizontal, 12).padding(.vertical, 7)
                            .glassSurface(radius: 12)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private var gameChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(model.games) { game in
                    let gid = game.id?.value ?? 0
                    Button {
                        Task { await model.selectGame(gid) }
                    } label: {
                        Text(game.name ?? "游戏").font(.caption.weight(.semibold))
                            .foregroundStyle(model.selectedGameID == gid ? .white : .primary)
                            .padding(.horizontal, 12).padding(.vertical, 7)
                            .background {
                                if model.selectedGameID == gid { Capsule().fill(BiliPalette.rose) }
                                else { Capsule().fill(.ultraThinMaterial) }
                            }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func contestCard(_ contest: EsportsContest) -> some View {
        VStack(spacing: 10) {
            HStack {
                Text(contest.season?.title ?? contest.gameStage ?? "赛事").font(.caption.weight(.semibold)).foregroundStyle(BiliPalette.sky).lineLimit(1)
                Spacer()
                PillTag(text: contest.statusText, tint: contest.statusText == "进行中" ? BiliPalette.rose : .secondary)
            }
            HStack {
                teamView(name: contest.home?.name, icon: contest.home?.iconURL, leading: true)
                Spacer()
                Text("\(contest.homeScore?.value ?? 0) : \(contest.awayScore?.value ?? 0)")
                    .font(.title3.weight(.bold).monospacedDigit())
                Spacer()
                teamView(name: contest.away?.name, icon: contest.away?.iconURL, leading: false)
            }
            HStack {
                if let ts = contest.startTime?.value {
                    Text(Self.dateText(ts)).font(.caption2).foregroundStyle(.secondary)
                }
                Spacer()
                if let stage = contest.gameStage {
                    Text(stage).font(.caption2).foregroundStyle(.secondary)
                }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity)
        .glassSurface(radius: 16)
    }

    private func teamView(name: String?, icon: String?, leading: Bool) -> some View {
        HStack(spacing: 8) {
            if !leading { Text(name ?? "TBD").font(.subheadline.weight(.semibold)).lineLimit(1) }
            AsyncImage(url: URL(string: icon ?? "")) { phase in
                if case .success(let img) = phase { img.resizable().scaledToFit() }
                else { Image(systemName: "shield").foregroundStyle(.secondary) }
            }
            .frame(width: 34, height: 34)
            if leading { Text(name ?? "TBD").font(.subheadline.weight(.semibold)).lineLimit(1) }
        }
    }

    static func dateText(_ ts: Int) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MM-dd HH:mm"
        return formatter.string(from: Date(timeIntervalSince1970: TimeInterval(ts)))
    }
}

@MainActor
final class MatchDetailModel: ObservableObject {
    @Published private(set) var contest: MatchInfoContest?
    @Published private(set) var loading = false
    @Published private(set) var errorMessage: String?
    private let api: BiliAPI
    private let cid: Int
    init(api: BiliAPI, cid: Int) { self.api = api; self.cid = cid }

    func load() async {
        loading = true
        errorMessage = nil
        do { contest = try await api.matchInfo(cid: cid) }
        catch { errorMessage = error.localizedDescription }
        loading = false
    }
}

struct MatchDetailSheet: View {
    let contest: EsportsContest
    let api: BiliAPI
    let vault: CredentialVault
    @StateObject private var model: MatchDetailModel
    @State private var showGrades = false
    @State private var showComments = false
    @State private var liveRoom: LiveRoom?
    @Environment(\.dismiss) private var dismiss

    init(contest: EsportsContest, api: BiliAPI, vault: CredentialVault) {
        self.contest = contest
        self.api = api
        self.vault = vault
        _model = StateObject(wrappedValue: MatchDetailModel(api: api, cid: contest.cid))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    if model.loading && model.contest == nil {
                        ProgressView().tint(BiliPalette.rose).padding(.top, 60)
                    } else if let info = model.contest {
                        detail(info)
                    } else if let error = model.errorMessage {
                        FeedStateView(message: error) { Task { await model.load() } }
                    } else {
                        fallback
                    }
                    HStack(spacing: 12) {
                        if contest.cid > 0 {
                            Button { showGrades = true } label: {
                                Label("查看选手评分", systemImage: "star.bubble")
                                    .font(.subheadline.weight(.semibold))
                                    .padding(.horizontal, 16).padding(.vertical, 9)
                                    .glassSurface(radius: 12)
                            }
                            .buttonStyle(.plain)
                        }
                        if contest.cid > 0 {
                            Button { showComments = true } label: {
                                Label("赛事讨论", systemImage: "bubble.left.and.bubble.right")
                                    .font(.subheadline.weight(.semibold))
                                    .padding(.horizontal, 16).padding(.vertical, 9)
                                    .glassSurface(radius: 12)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    if let info = model.contest, let liveID = info.liveRoom?.value ?? contest.liveRoom?.value, liveID > 0 {
                        Button {
                            liveRoom = LiveRoom(roomid: FlexibleInt(liveID), uid: nil, uname: nil, title: info.season?.title ?? contest.season?.title ?? "赛事直播", userCover: nil, cover: nil, online: nil, areaName: nil, parentAreaName: nil, liveStatus: FlexibleInt(1))
                        } label: {
                            Label("进入直播间", systemImage: "play.tv.fill")
                                .font(.subheadline.weight(.semibold))
                                .padding(.horizontal, 18).padding(.vertical, 10)
                                .background(BiliPalette.rose, in: Capsule())
                                .foregroundStyle(.white)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(16)
            }
            .navigationTitle("比赛详情")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("完成") { dismiss() } } }
            .task { await model.load() }
            .navigationDestination(for: String.self) { bvid in
                VideoDetailView(bvid: bvid, api: api, vault: vault)
            }
            .sheet(isPresented: $showGrades) {
                MatchGradeSheet(contest: contest, api: api, vault: vault)
            }
            .sheet(isPresented: $showComments) {
                NavigationStack {
                    ScrollView {
                        CommentSection(api: api, vault: vault, aid: contest.cid, type: 27, contextTitle: contest.season?.title ?? "电竞赛事")
                            .padding(14)
                    }
                    .navigationTitle("赛事讨论")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("完成") { showComments = false } } }
                }
            }
            .fullScreenCover(item: $liveRoom) { room in
                NavigationStack {
                    LiveRoomScreen(room: room, api: api, vault: vault)
                }
            }
        }
    }

    private func detail(_ info: MatchInfoContest) -> some View {
        VStack(spacing: 16) {
            VStack(spacing: 6) {
                Text(info.season?.title ?? "电竞赛事").font(.headline)
                Text(info.gameStage ?? "").font(.caption).foregroundStyle(.secondary)
            }
            HStack(alignment: .center, spacing: 14) {
                teamColumn(title: info.homeTeam?.title ?? contest.home?.name, icon: info.homeTeam?.iconURL ?? contest.home?.iconURL)
                VStack(spacing: 4) {
                    Text("\(info.homeScore?.value ?? contest.homeScore?.value ?? 0) : \(info.awayScore?.value ?? contest.awayScore?.value ?? 0)")
                        .font(.largeTitle.weight(.bold).monospacedDigit())
                    Text(statusText(info.contestStatus?.value ?? contest.contestStatus?.value ?? 0)).font(.caption).foregroundStyle(BiliPalette.rose)
                }
                teamColumn(title: info.awayTeam?.title ?? contest.away?.name, icon: info.awayTeam?.iconURL ?? contest.away?.iconURL)
            }
            .padding(16)
            .frame(maxWidth: .infinity)
            .glassSurface(radius: 18)
            if let ts = info.stime?.value ?? contest.startTime?.value {
                Text("开赛时间：\(EsportsScreen.dateText(ts))").font(.caption).foregroundStyle(.secondary)
            }
            if let bvid = Self.extractBV(info.playback ?? contest.playBack ?? "") {
                NavigationLink(value: bvid) {
                    Label("观看比赛回放", systemImage: "play.rectangle.fill")
                        .font(.subheadline.weight(.semibold))
                        .padding(.horizontal, 18).padding(.vertical, 10)
                        .background(BiliPalette.rose, in: Capsule())
                        .foregroundStyle(.white)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var fallback: some View {
        VStack(spacing: 12) {
            Text("\(contest.home?.name ?? "TBD")  \(contest.homeScore?.value ?? 0) : \(contest.awayScore?.value ?? 0)  \(contest.away?.name ?? "TBD")")
                .font(.headline)
            Text(contest.season?.title ?? contest.gameStage ?? "").font(.caption).foregroundStyle(.secondary)
            if let bvid = Self.extractBV(contest.playBack ?? "") {
                NavigationLink(value: bvid) {
                    Label("观看比赛回放", systemImage: "play.rectangle.fill")
                        .font(.subheadline.weight(.semibold))
                }
            }
        }
        .padding(20)
        .glassSurface(radius: 16)
    }

    private func teamColumn(title: String?, icon: String?) -> some View {
        VStack(spacing: 8) {
            AsyncImage(url: URL(string: icon ?? "")) { phase in
                if case .success(let img) = phase { img.resizable().scaledToFit() }
                else { Image(systemName: "shield").font(.title).foregroundStyle(.secondary) }
            }
            .frame(width: 56, height: 56)
            Text(title ?? "TBD").font(.subheadline.weight(.semibold)).multilineTextAlignment(.center).lineLimit(2)
        }
        .frame(maxWidth: .infinity)
    }

    private func statusText(_ status: Int) -> String {
        switch status {
        case 0: return "未开始"
        case 1, 2: return "进行中"
        case 3: return "已结束"
        default: return "进行中"
        }
    }

    static func extractBV(_ url: String) -> String? {
        guard let range = url.range(of: "BV[0-9A-Za-z]{10}", options: .regularExpression) else { return nil }
        return String(url[range])
    }
}