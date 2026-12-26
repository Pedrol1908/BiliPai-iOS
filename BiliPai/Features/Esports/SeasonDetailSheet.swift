import SwiftUI

@MainActor
final class SeasonDetailModel: ObservableObject {
    @Published private(set) var detail: EsportsSeasonDetail?
    @Published private(set) var loading = false
    @Published private(set) var errorMessage: String?
    private let api: BiliAPI
    private let seasonID: Int

    init(api: BiliAPI, seasonID: Int) { self.api = api; self.seasonID = seasonID }

    func load() async {
        loading = true
        errorMessage = nil
        do { detail = try await api.esportsSeasonDetail(seasonID: seasonID) }
        catch { errorMessage = error.localizedDescription }
        loading = false
    }
}

/// 赛季系列赛与积分榜（适配上游 LiveMatchSeasonSheet / LiveMatchBracket / LiveMatchStanding）
struct SeasonDetailSheet: View {
    let season: EsportsSeasonInfo
    let api: BiliAPI
    @StateObject private var model: SeasonDetailModel
    @Environment(\.dismiss) private var dismiss

    init(season: EsportsSeasonInfo, api: BiliAPI) {
        self.season = season
        self.api = api
        _model = StateObject(wrappedValue: SeasonDetailModel(api: api, seasonID: season.id?.value ?? 0))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if model.loading && model.detail == nil {
                        ProgressView().tint(BiliPalette.rose).padding(.top, 60)
                    } else if let error = model.errorMessage, model.detail == nil {
                        FeedStateView(message: error) { Task { await model.load() } }
                    } else if let detail = model.detail {
                        header(detail)
                        if let list = detail.list, !list.isEmpty {
                            ForEach(list) { entry in seriesCard(entry) }
                        } else {
                            Text("暂无积分榜数据").font(.footnote).foregroundStyle(.secondary)
                        }
                    }
                }
                .padding(16)
            }
            .navigationTitle("赛季 · 积分榜")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("完成") { dismiss() } } }
            .task { await model.load() }
        }
    }

    private func header(_ detail: EsportsSeasonDetail) -> some View {
        HStack(spacing: 12) {
            AsyncImage(url: URL(string: EsportsURL.image(season.logo) ?? "")) { phase in
                if case .success(let img) = phase { img.resizable().scaledToFit() }
                else { Image(systemName: "trophy.fill").font(.title).foregroundStyle(BiliPalette.rose) }
            }
            .frame(width: 48, height: 48)
            VStack(alignment: .leading, spacing: 4) {
                Text(detail.season?.title ?? season.title ?? "赛季").font(.headline)
                if let sub = season.subTitle, !sub.isEmpty {
                    Text(sub).font(.caption).foregroundStyle(.secondary).lineLimit(2)
                }
                if let s = season.stime?.value, let e = season.etime?.value {
                    Text("\(EsportsScreen.dateText(s)) ~ \(EsportsScreen.dateText(e))").font(.caption2).foregroundStyle(.secondary)
                }
            }
            Spacer()
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassSurface(radius: 16)
    }

    private func seriesCard(_ entry: EsportsSeriesEntry) -> some View {
        let teams = (entry.point?.totalTeams ?? []).sorted { ($0.rank?.value ?? 99) < ($1.rank?.value ?? 99) }
        return VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Text(entry.series?.parentTitle ?? "阶段").font(.subheadline.weight(.bold))
                if let child = entry.series?.childTitle, !child.isEmpty {
                    Text(child).font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
            }
            if teams.isEmpty {
                Text("该阶段暂无队伍积分数据").font(.caption).foregroundStyle(.secondary)
            } else {
                HStack(spacing: 6) {
                    Text("#").frame(width: 22, alignment: .leading)
                    Text("战队").frame(maxWidth: .infinity, alignment: .leading)
                    Text("胜/负").frame(width: 48, alignment: .center)
                    Text("积分").frame(width: 36, alignment: .trailing)
                }
                .font(.caption2)
                .foregroundStyle(.secondary)
                ForEach(teams) { team in
                    HStack(spacing: 6) {
                        Text("\(team.rank?.value ?? 0)")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle((team.rank?.value ?? 99) <= 3 ? BiliPalette.rose : .secondary)
                            .frame(width: 22, alignment: .leading)
                        AsyncImage(url: URL(string: team.iconURL ?? "")) { phase in
                            if case .success(let img) = phase { img.resizable().scaledToFit() }
                            else { Image(systemName: "shield").font(.caption2).foregroundStyle(.secondary) }
                        }
                        .frame(width: 22, height: 22)
                        Text(team.teamName ?? "").font(.caption.weight(.medium)).lineLimit(1).frame(maxWidth: .infinity, alignment: .leading)
                        Text("\(team.winTimes?.value ?? 0)/\(team.loseTimes?.value ?? 0)").font(.caption.monospacedDigit()).frame(width: 48, alignment: .center)
                        Text("\(team.score?.value ?? 0)").font(.caption.weight(.semibold).monospacedDigit()).frame(width: 36, alignment: .trailing)
                    }
                }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassSurface(radius: 14)
    }
}