import Foundation

/// 上游 plugin/LocalSponsorCommunityBackup.kt 的 Swift 对照：空降助手社区备份库（文件名 sponsor_block_community.db、表 sponsorTimes/segments、BV 号正则与 UUID 主键去重导入）。
let SPONSOR_BACKUP_DATABASE_FILENAME = "sponsor_block_community.db"
let SPONSOR_BACKUP_SEGMENTS_TABLE = "segments"
let SPONSOR_BACKUP_COPY_TABLE = "sponsorTimes"
let SPONSOR_BACKUP_SEGMENT_COLUMNS = ["bvid", "cid", "uuid", "start", "end", "category", "action", "votes", "locked"]

func isValidBilibiliVideoId(_ value: String) -> Bool {
    value.range(of: "^BV[0-9A-Za-z]{10}$", options: .regularExpression) != nil
}

func parseSponsorBackupCopyHeader(_ line: String) -> String? {
    let pattern = "^COPY (?:public\\.)?\"?sponsorTimes\"? \\(([^)]+)\\) FROM stdin;$"
    guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else { return nil }
    let ns = line as NSString
    guard let match = regex.firstMatch(in: line, options: [], range: NSRange(location: 0, length: ns.length)), match.numberOfRanges > 1 else { return nil }
    return ns.substring(with: match.range(at: 1))
}

struct LocalSponsorCommunityBackupSpec: Equatable {
    var databaseExists: Bool
    var segmentCount: Int
    var includeUnscoped: Bool
    var isImporting: Bool
    var hasCommunityBackup: Bool
}

func resolveLocalSponsorCommunityBackupSpec(databaseExists: Bool, segmentCount: Int, includeUnscoped: Bool, isImporting: Bool) -> LocalSponsorCommunityBackupSpec {
    LocalSponsorCommunityBackupSpec(databaseExists: databaseExists, segmentCount: max(segmentCount, 0), includeUnscoped: includeUnscoped, isImporting: isImporting, hasCommunityBackup: databaseExists && segmentCount > 0)
}

func sponsorBackupCidClause(includeUnscoped: Bool) -> String {
    includeUnscoped ? "cid IN (?, 0)" : "cid = ? AND cid > 0"
}