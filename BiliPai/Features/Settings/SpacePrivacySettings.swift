import SwiftUI

/// 空间公开范围选项（对齐上游 SpacePrivacyPolicy.kt）
enum SpacePrivacyOption: String, CaseIterable, Identifiable {
    case favorites = "fav_video"
    case bangumi
    case comics = "comic"
    case coins = "coins_video"
    case likes = "likes_video"
    case games = "played_game"
    case dress = "dress_up"
    case following = "disable_following"
    case fans = "disable_show_fans"
    case medal = "close_space_medal"
    case medalWall = "only_show_wearing"
    case school = "disable_show_school"
    case liveReplay = "live_playback"
    case charge = "charge_video"
    case lesson = "lesson_video"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .favorites: return "公开我的收藏"
        case .bangumi: return "公开我的追番追剧"
        case .comics: return "公开我的追漫"
        case .coins: return "公开最近投币的视频"
        case .likes: return "公开最近点赞的视频"
        case .games: return "公开最近玩过的游戏"
        case .dress: return "公开拥有的粉丝装扮"
        case .following: return "公开我的关注列表"
        case .fans: return "公开我的粉丝列表"
        case .medal: return "公开佩戴的粉丝勋章"
        case .medalWall: return "勋章墙公开显示所有粉丝勋章"
        case .school: return "公开学校信息"
        case .liveReplay: return "展示直播回放"
        case .charge: return "展示包月充电专属视频"
        case .lesson: return "展示课堂视频"
        }
    }

    var group: String {
        switch self {
        case .favorites, .bangumi, .comics, .coins, .likes, .games, .dress, .following, .fans: return "内容与列表"
        case .medal, .medalWall, .school: return "资料与勋章"
        case .liveReplay, .charge, .lesson: return "投稿列表展示"
        }
    }

    var reversed: Bool {
        switch self {
        case .following, .fans, .medal, .medalWall, .school: return true
        default: return false
        }
    }

    /// 服务端 raw 0/1 转界面勾选状态，非 0/1 视为不可用
    func checked(from raw: Int?) -> Bool? {
        guard let raw, raw == 0 || raw == 1 else { return nil }
        return (raw == 1) != reversed
    }

    func raw(checked: Bool) -> Int {
        checked != reversed ? 1 : 0
    }

    func rawValue(in payload: SpacePrivacyPayload) -> Int? {
        switch self {
        case .favorites: return payload.favVideo?.value
        case .bangumi: return payload.bangumi?.value
        case .comics: return payload.comic?.value
        case .coins: return payload.coinsVideo?.value
        case .likes: return payload.likesVideo?.value
        case .games: return payload.playedGame?.value
        case .dress: return payload.dressUp?.value
        case .following: return payload.disableFollowing?.value
        case .fans: return payload.disableShowFans?.value
        case .medal: return payload.closeSpaceMedal?.value
        case .medalWall: return payload.onlyShowWearing?.value
        case .school: return payload.disableShowSchool?.value
        case .liveReplay: return payload.livePlayback?.value
        case .charge: return payload.chargeVideo?.value
        case .lesson: return payload.lessonVideo?.value
        }
    }
}

@MainActor
final class SpacePrivacyModel: ObservableObject {
    @Published private(set) var loading = false
    @Published private(set) var saving = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var status: String?
    @Published private var original: [String: Int] = [:]
    @Published private var draft: [String: Int] = [:]
    private let api: BiliAPI
    private let vault: CredentialVault

    init(api: BiliAPI, vault: CredentialVault) { self.api = api; self.vault = vault }

    func load() async {
        guard vault.isLoggedIn, let mid = vault.profile?.mid else {
            errorMessage = "请先登录后管理空间公开范围"
            return
        }
        loading = true
        errorMessage = nil
        status = nil
        do {
            let payload = try await api.spacePrivacy(mid: mid)
            var values: [String: Int] = [:]
            if let payload {
                for option in SpacePrivacyOption.allCases {
                    if let raw = option.rawValue(in: payload) { values[option.rawValue] = raw }
                }
            }
            original = values
            draft = values
        } catch {
            errorMessage = error.localizedDescription
        }
        loading = false
    }

    func checked(_ option: SpacePrivacyOption) -> Bool? { option.checked(from: draft[option.rawValue]) }
    func available(_ option: SpacePrivacyOption) -> Bool { draft[option.rawValue] != nil }

    func set(_ option: SpacePrivacyOption, checked: Bool) {
        guard available(option) else { return }
        draft[option.rawValue] = option.raw(checked: checked)
    }

    var changes: [String: Int] {
        var diff: [String: Int] = [:]
        for option in SpacePrivacyOption.allCases {
            if let before = original[option.rawValue], let after = draft[option.rawValue], before != after {
                diff[option.rawValue] = after
            }
        }
        return diff
    }

    var hasChanges: Bool { !changes.isEmpty }

    func save() async {
        guard !saving, hasChanges else { return }
        saving = true
        errorMessage = nil
        status = nil
        do {
            _ = try await api.updateSpacePrivacy(changes)
            original = draft
            status = "空间公开范围已保存"
        } catch {
            errorMessage = "保存失败，修改已保留，请重试：\(error.localizedDescription)"
        }
        saving = false
    }
}

struct SpacePrivacySettingsView: View {
    @StateObject private var model: SpacePrivacyModel
    private let groups = ["内容与列表", "资料与勋章", "投稿列表展示"]

    init(api: BiliAPI, vault: CredentialVault) {
        _model = StateObject(wrappedValue: SpacePrivacyModel(api: api, vault: vault))
    }

    var body: some View {
        Form {
            if let error = model.errorMessage {
                Section { Text(error).font(.footnote).foregroundStyle(.red) }
            }
            if let status = model.status {
                Section { Text(status).font(.footnote).foregroundStyle(BiliPalette.rose) }
            }
            if model.loading {
                Section { HStack { ProgressView(); Text("正在读取空间公开范围…") }.font(.caption) }
            }
            ForEach(groups, id: \.self) { group in
                Section(group) {
                    ForEach(SpacePrivacyOption.allCases.filter { $0.group == group }) { option in
                        Toggle(option.title, isOn: Binding(
                            get: { model.checked(option) ?? false },
                            set: { model.set(option, checked: $0) }
                        ))
                        .disabled(!model.available(option) || model.loading || model.saving)
                        if !model.available(option) {
                            Text("该项当前不可用").font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }
            }
            Section {
                Button(model.saving ? "保存中…" : "保存") { Task { await model.save() } }
                    .disabled(!model.hasChanges || model.saving || model.loading)
                Text("仅提交服务端提供且本次实际修改的开关。")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
        .navigationTitle("空间隐私设置")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("重新读取") { Task { await model.load() } }
                    .disabled(model.loading || model.saving || model.hasChanges)
            }
        }
        .task { await model.load() }
    }
}
