import Foundation

/// 上游 SpacePrivacyPolicy.kt 的 Swift 对照：空间隐私分组/选项字段与反转语义、仅提交实际修改的已知开关。
enum SpacePrivacyGroup: Equatable {
    case content, profile, submissions
    var title: String {
        switch self { case .content: return "内容与列表"; case .profile: return "资料与勋章"; case .submissions: return "投稿列表展示" }
    }
}

enum SpacePrivacyPolicyOption: String, CaseIterable {
    case favorites, bangumi, comics, coins, likes, games, dress, following, fans, medal, medalWall, school, liveReplay, charge, lesson

    var field: String {
        switch self {
        case .favorites: return "fav_video"
        case .bangumi: return "bangumi"
        case .comics: return "comic"
        case .coins: return "coins_video"
        case .likes: return "likes_video"
        case .games: return "played_game"
        case .dress: return "dress_up"
        case .following: return "disable_following"
        case .fans: return "disable_show_fans"
        case .medal: return "close_space_medal"
        case .medalWall: return "only_show_wearing"
        case .school: return "disable_show_school"
        case .liveReplay: return "live_playback"
        case .charge: return "charge_video"
        case .lesson: return "lesson_video"
        }
    }

    var group: SpacePrivacyGroup {
        switch self {
        case .favorites, .bangumi, .comics, .coins, .likes, .games, .dress, .following, .fans: return .content
        case .medal, .medalWall, .school: return .profile
        case .liveReplay, .charge, .lesson: return .submissions
        }
    }

    var reversed: Bool {
        switch self {
        case .following, .fans, .medal, .medalWall, .school: return true
        default: return false
        }
    }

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

    func checked(raw: Int?) -> Bool? {
        switch raw { case 0: return reversed; case 1: return !reversed; default: return nil }
    }

    func raw(checked: Bool) -> Int { checked != reversed ? 1 : 0 }
}

enum SpacePrivacyPolicy {
    static func spacePrivacyChanges(original: [String: Int]?, draft: [String: Int]) -> [String: Int] {
        var changes: [String: Int] = [:]
        for option in SpacePrivacyPolicyOption.allCases {
            guard let before = original?[option.field], (0...1).contains(before), let after = draft[option.field], (0...1).contains(after), before != after else { continue }
            changes[option.field] = after
        }
        return changes
    }
}