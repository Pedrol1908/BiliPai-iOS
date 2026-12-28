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
    @Published private(set) var submitting = false
    @Published private(set) var feedback: String?
    @Published var game = 1
    @Published private(set) var availableGames = 1
    private let api: BiliAPI
    private let vault: CredentialVault
    private let cid: Int

    static let ratingScores = [0, 2, 4, 6, 8, 10]

    init(api: BiliAPI, vault: CredentialVault, cid: Int) {
        self.api = api
        self.vault = vault
        self.cid = cid
    }

    var isLoggedIn: Bool {
        vault.isLoggedIn && !(vault.cookies["bili_jct"] ?? "").isEmpty
    }

    func load(game: Int? = nil) async {
        if let game { self.game = game }
        loading = true
        errorMessage = nil
        do {
            let data = try await api.matchGrades(cid: cid, bo: self.game)
            grades = data
            let resolved = max(availableGames, data.currentBo?.value ?? 1)
            availableGames = min(max(resolved, 1), 99)
        } catch {
            errorMessage = error.localizedDescription
        }
        loading = false
    }

    func selectGame(_ value: Int) async {
        guard value != game else { return }
        feedback = nil
        await load(game: value)
    }

    @discardableResult
    func submit(player: EsportsPlayerGrade, score: Int, message: String) async -> Bool {
        guard !submitting, !loading else { return false }
        let trimmed = message.trimmingCharacters(in: .whitespacesAndNewlines)
        guard Self.ratingScores.contains(score) else { feedback = "请选择 0–10 的评分"; return false }
        guard trimmed.count <= 1000 else { feedback = "评论最多 1000 字"; return false }
        guard isLoggedIn else { feedback = "请先登录后参与评分和评论"; return false }
        guard let pid = player.playerId?.value, pid > 0 else { return false }
        let hasComment = !trimmed.isEmpty
        let aid = grades?.aid?.value ?? 0
        let gradeID = player.gradeId ?? ""
        if hasComment {
            guard aid > 0, let gid = Int(gradeID), gid > 0 else {
                feedback = "该选手暂不支持评分评论"
                return false
            }
        }
        submitting = true
        feedback = nil
        var accepted = false
        do {
            if hasComment {
                _ = try await api.submitMatchGradeComment(aid: aid, gradeID: gradeID, score: score, message: trimmed)
            } else {
                _ = try await api.submitMatchGrade(cid: cid, bo: game, playerID: pid, score: score)
            }
            accepted = true
            applyConfirmed(player: player, score: score)
            feedback = hasComment ? "评分评论已发布" : "评分已提交"
            if let refreshed = try? await api.matchGrades(cid: cid, bo: game) {
                grades = Self.applyingConfirmed(refreshed, player: player, score: score)
                availableGames = min(max(max(availableGames, refreshed.currentBo?.value ?? 1), 1), 99)
            }
        } catch {
            feedback = accepted ? "提交成功，最新统计暂未刷新" : Self.describe(error)
        }
        submitting = false
        return accepted
    }

    private func applyConfirmed(player: EsportsPlayerGrade, score: Int) {
        if let current = grades {
            grades = Self.applyingConfirmed(current, player: player, score: score)
        }
    }

    static func applyingConfirmed(_ data: EsportsGrades, player: EsportsPlayerGrade, score: Int) -> EsportsGrades {
        func update(_ team: EsportsGradeTeam?) -> EsportsGradeTeam? {
            guard let team else { return nil }
            let players = (team.playerGradeDetail ?? []).map { p -> EsportsPlayerGrade in
                guard p.playerId?.value == player.playerId?.value, p.gradeId == player.gradeId else { return p }
                return p.confirmed(score: score)
            }
            return EsportsGradeTeam(name: team.name, playerGradeDetail: players)
        }
        return EsportsGrades(
            aid: data.aid,
            teams: (data.teams ?? []).map { update($0) ?? $0 },
            homeTeam: update(data.homeTeam),
            awayTeam: update(data.awayTeam),
            currentBo: data.currentBo,
            replayUrl: data.replayUrl,
            liveRoom: data.liveRoom
        )
    }

    static func describe(_ error: Error) -> String {
        if case BiliError.api(let code, let message) = error {
            switch code {
            case -101: return "登录已过期，请重新登录"
            case 84088: return "比赛尚未开始，暂不能评分"
            default: return message.isEmpty ? "提交失败（\(code)）" : message
            }
        }
        return error.localizedDescription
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

/// 选手评分（适配上游 LiveMatchPlayerGradeSheet / LiveMatchGradesResponse / 评分提交）
struct MatchGradeSheet: View {
    let contest: EsportsContest
    let api: BiliAPI
    @StateObject private var model: MatchGradeModel
    @State private var selectedPlayer: EsportsPlayerGrade?
    @Environment(\.dismiss) private var dismiss

    init(contest: EsportsContest, api: BiliAPI, vault: CredentialVault) {
        self.contest = contest
        self.api = api
        _model = StateObject(wrappedValue: MatchGradeModel(api: api, vault: vault, cid: contest.cid))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    if model.availableGames > 1 { gamePicker }
                    if let feedback = model.feedback {
                        Text(feedback)
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(BiliPalette.rose)
                    }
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
            .task { if model.grades == nil { await model.load() } }
            .sheet(item: $selectedPlayer) { player in
                PlayerGradeSheet(player: player, aid: model.grades?.aid?.value ?? 0, game: model.game, model: model)
            }
        }
    }

    private var gamePicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(1...model.availableGames, id: \.self) { idx in
                    Button { Task { await model.selectGame(idx) } } label: {
                        Text("第\(idx)局")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(model.game == idx ? .white : .primary)
                            .padding(.horizontal, 12).padding(.vertical, 6)
                            .background {
                                if model.game == idx { Capsule().fill(BiliPalette.rose) }
                                else { Capsule().fill(.ultraThinMaterial) }
                            }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func teamSection(name: String, players: [EsportsPlayerGrade]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(name).font(.subheadline.weight(.bold))
            ForEach(players) { player in
                Button { selectedPlayer = player } label: { playerRow(player) }
                    .buttonStyle(.plain)
            }
        }
    }

    private func playerRow(_ player: EsportsPlayerGrade) -> some View {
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
                Text(player.rated ? "我的评分 \(player.userScore ?? 0)" : "评分/评论")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(BiliPalette.rose)
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassSurface(radius: 12)
    }
}

/// 选手评分与评论（适配上游 LiveMatchPlayerGradeSheet）
struct PlayerGradeSheet: View {
    let player: EsportsPlayerGrade
    let aid: Int
    let game: Int
    @ObservedObject var model: MatchGradeModel
    @Environment(\.dismiss) private var dismiss
    @State private var score = -1
    @State private var message = ""
    @State private var initialized = false

    private var canComment: Bool {
        aid > 0 && (Int(player.gradeId ?? "") ?? 0) > 0
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    playerHeader
                    VStack(alignment: .leading, spacing: 8) {
                        Text("我的评分").font(.subheadline.weight(.semibold))
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 62), spacing: 8)], spacing: 8) {
                            ForEach(MatchGradeModel.ratingScores, id: \.self) { value in
                                Button {
                                    score = value
                                } label: {
                                    Text("\(value)分")
                                        .font(.subheadline.weight(.semibold).monospacedDigit())
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 9)
                                        .foregroundStyle(score == value ? .white : .primary)
                                        .background {
                                            if score == value { Capsule().fill(BiliPalette.rose) }
                                            else { Capsule().fill(.ultraThinMaterial) }
                                        }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        Text("评分评论（可选，最多 1000 字）").font(.subheadline.weight(.semibold))
                        TextField(canComment ? "写下你的点评…" : "该选手暂不支持评分评论", text: $message, axis: .vertical)
                            .lineLimit(3...6)
                            .textFieldStyle(.plain)
                            .padding(10)
                            .glassSurface(radius: 12)
                            .disabled(!canComment)
                            .onChange(of: message) { _, newValue in
                                if newValue.count > 1000 { message = String(newValue.prefix(1000)) }
                            }
                        Text("\(message.count)/1000").font(.caption2).foregroundStyle(.secondary)
                    }
                    if let feedback = model.feedback {
                        Text(feedback).font(.footnote.weight(.semibold)).foregroundStyle(.secondary)
                    }
                    if !model.isLoggedIn {
                        Text("请先登录后参与评分和评论").font(.footnote).foregroundStyle(.secondary)
                    }
                    Button {
                        Task {
                            let ok = await model.submit(player: player, score: score, message: message)
                            if ok {
                                message = ""
                                dismiss()
                            }
                        }
                    } label: {
                        HStack {
                            if model.submitting { ProgressView().tint(.white) }
                            Text(model.submitting ? "提交中…" : (message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "提交评分" : "发布评分评论"))
                                .font(.subheadline.weight(.semibold))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 11)
                        .background(BiliPalette.rose, in: Capsule())
                        .foregroundStyle(.white)
                        .opacity(score < 0 || model.submitting ? 0.5 : 1)
                    }
                    .buttonStyle(.plain)
                    .disabled(score < 0 || model.submitting)
                    Text("评分提交后将以服务端最新统计为准")
                        .font(.caption2).foregroundStyle(.secondary)
                }
                .padding(16)
            }
            .navigationTitle("选手评分")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("关闭") { dismiss() } } }
            .onAppear {
                if !initialized {
                    score = player.rated ? (player.userScore ?? -1) : -1
                    initialized = true
                }
            }
        }
    }

    private var playerHeader: some View {
        HStack(spacing: 12) {
            AsyncImage(url: URL(string: player.portraitURL ?? "")) { phase in
                if case .success(let img) = phase { img.resizable().scaledToFill() }
                else { Circle().fill(BiliPalette.brandGradient) }
            }
            .frame(width: 52, height: 52)
            .clipShape(Circle())
            VStack(alignment: .leading, spacing: 4) {
                Text(player.nickname ?? "选手").font(.headline.weight(.bold))
                HStack(spacing: 8) {
                    if let position = player.position, !position.isEmpty {
                        Text(position).font(.caption).foregroundStyle(.secondary)
                    }
                    Text("均分 \(player.avgGrade ?? "--")").font(.caption.weight(.semibold)).foregroundStyle(BiliPalette.rose)
                }
            }
            Spacer()
        }
        .padding(12)
        .glassSurface(radius: 14)
    }
}