import Foundation

/// 上游 LiveMatchGradeInteractionPolicy.kt 的 Swift 对照：直播赛事选手评分/评论参数与已确认评分合并。
let liveMatchRatingScores = [0, 2, 4, 6, 8, 10]
struct LiveMatchGradePlayer: Equatable { var playerId: Int64; var gradeId: String; var rated: Bool; var userScore: Int? }
struct LiveMatchGradeTeam: Equatable { var players: [LiveMatchGradePlayer] }
struct LiveMatchGrades: Equatable { var teams: [LiveMatchGradeTeam]; var home: LiveMatchGradeTeam?; var away: LiveMatchGradeTeam? }

enum LiveMatchGradeInteractionPolicy {
    static func gradeFields(contest: Int64, game: Int, player: Int64, score: Int, csrf: String) -> [String: String] {
        guard contest > 0, game > 0, player > 0, liveMatchRatingScores.contains(score), !csrf.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return [:] }
        return ["cid": "\(contest)", "bo": "\(game)", "player_id": "\(player)", "score": "\(score)", "csrf": csrf]
    }

    static func gradeCommentFields(aid: Int64, gradeId: String, score: Int, message: String, csrf: String) -> [String: String] {
        let trimmed = message.trimmingCharacters(in: .whitespacesAndNewlines)
        guard aid > 0, let gid = Int64(gradeId), gid > 0, liveMatchRatingScores.contains(score), !trimmed.isEmpty, message.count <= 1000, !csrf.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return [:] }
        return ["oid": "\(aid)", "type": "1", "plat": "1", "message": trimmed, "grade_id": gradeId, "grade_score": "\(score)", "csrf": csrf]
    }

    static func gradeCommentQuery(aid: Int64, gradeId: String, offset: String, mode: Int) -> [String: String] {
        guard aid > 0, let gid = Int64(gradeId), gid > 0, mode == 2 || mode == 3 else { return [:] }
        let pagination = (try? JSONSerialization.data(withJSONObject: ["offset": offset])).flatMap { String(data: $0, encoding: .utf8) } ?? "{\"offset\":\"\(offset)\"}"
        return ["oid": "\(aid)", "type": "1", "mode": "\(mode)", "flag_type": "1", "flag_id": gradeId, "web_location": "1315875", "pagination_str": pagination]
    }

    static func withConfirmedRating(_ grades: LiveMatchGrades, playerId: Int64, gradeId: String, score: Int) -> LiveMatchGrades {
        func update(_ team: LiveMatchGradeTeam) -> LiveMatchGradeTeam {
            var copy = team
            copy.players = team.players.map { player in
                guard player.playerId == playerId && player.gradeId == gradeId else { return player }
                var updated = player; updated.rated = true; updated.userScore = score; return updated
            }
            return copy
        }
        var result = grades
        result.teams = grades.teams.map(update)
        result.home = grades.home.map(update)
        result.away = grades.away.map(update)
        return result
    }
}