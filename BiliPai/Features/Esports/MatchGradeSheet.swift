import SwiftUI

struct GradeTeamGroup: Identifiable {
    let id: String
    let name: String
    let players: [EsportsPlayerGrade]
}

@MainActor
final class MatchGradeModel: ObservableObject {
    @Published private(set) var grades: EsportsGrades?
    @Published private(set) var loading = false
    @Published private(set) var errorMessage: String?
    private let api: BiliAPI
    private let cid: Int

    init(api: BiliAPI, cid: Int) { self.api = api; self.cid = cid }

    func load() async {
        loading = true
        errorMessage = nil
        do { grades = try await api.matchGrades(cid: cid, bo: 1) }
        catch { errorMessage = error.localizedDescription }
        loading = false
    }

    var teamGroups: [GradeTeamGroup] {
        guard let grades else { return [] }
        var groups: [GradeTeamGroup] = []
        if let home = grades.homeTeam, let players = home.playerGradeDetail, !players.isEmpty {
            groups.append(GradeTeamGroup(id: "home", name: home.name ?? "主队", players: players))
        }
        if let away = grades.awayTeam, let players = away.playerGradeDetail, !players.isEmpty {
            groups.append(GradeTeamGroup(id: "away", name: away.name ?? "客队", players: players))
        }
        if groups.isEmpty {
            for (idx, team) in (grades.teams ?? []).enumerated() {
                if let players = team.playerGradeDetail, !players.isEmpty {
                    groups.append(GradeTeamGroup(id: "team-\(idx)", name: team.name ?? "战队", players: players))
                }
            }
        }
        return groups
    }
}

/// 选手评分（适配上游 LiveMatchPlayerGradeSheet / LiveMatchGradesResponse）
struct MatchGradeSheet: View {
    let contest: EsportsContest
    let api: BiliAPI
    @StateObject private var model: MatchGradeModel
    @Environment(\.dismiss) private var dismiss

    init(contest: EsportsContest, api: BiliAPI) {
        self.contest = contest
        self.api = api
        _model = StateObject(wrappedValue: MatchGradeModel(api: api, cid: contest.cid))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    if model.loading && model.grades == nil {
                        ProgressView().tint(BiliPalette.rose).padding(.top, 60)
                    } else if let error = model.errorMessage, model.grades == nil {
                        FeedStateView(message: error) { Task { await model.load() } }
                    } else if model.teamGroups.isEmpty {
                        FeedStateView(message: "该场比赛暂无选手评分数据（评分通常在有评分的已结束赛事中提供）", retry: nil)
                    } else {
                        ForEach(model.teamGroups) { group in
                            teamSection(name: group.name, players: group.players)
                        }
                    }
                }
                .padding(16)
            }
            .navigationTitle("选手评分")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("完成") { dismiss() } } }
            .task { await model.load() }
        }
    }

    private func teamSection(name: String, players: [EsportsPlayerGrade]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(name).font(.subheadline.weight(.bold))
            ForEach(players) { player in
                HStack(spacing: 10) {
                    AsyncImage(url: URL(string: player.portraitURL ?? "")) { phase in
                        if case .success(let img) = phase { img.resizable().scaledToFill() }
                        else { Circle().fill(BiliPalette.brandGradient) }
                    }
                    .frame(width: 40, height: 40)
                    .clipShape(Circle())
                    VStack(alignment: .leading, spacing: 3) {
                        Text(player.nickname ?? "选手").font(.subheadline.weight(.semibold))
                        HStack(spacing: 8) {
                            if let position = player.position, !position.isEmpty {
                                Text(position).font(.caption2).foregroundStyle(.secondary)
                            }
                            if let k = player.kill?.value, let d = player.death?.value, let a = player.assist?.value {
                                Text("KDA \(k)/\(d)/\(a)").font(.caption2.monospacedDigit()).foregroundStyle(.secondary)
                            }
                        }
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(player.avgGrade ?? "--").font(.headline.weight(.bold)).foregroundStyle(BiliPalette.rose)
                        if let users = player.gradeUsers?.value {
                            Text("\(compactCount(users))人评分").font(.caption2).foregroundStyle(.secondary)
                        }
                    }
                }
                .padding(10)
                .glassSurface(radius: 12)
            }
        }
    }
}