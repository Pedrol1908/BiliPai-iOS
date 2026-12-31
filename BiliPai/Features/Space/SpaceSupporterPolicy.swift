import Foundation

/// 上游 SpaceSupporterPolicy.kt 的 Swift 对照：空间头部充电/大航海支持者分组与前 3 头像展示数据。
struct SpaceSupporterUser: Equatable {
    var avatar: String = ""
    var face: String = ""
}

struct SpaceElecBlock: Equatable {
    var total: Int64 = 0
    var list: [SpaceSupporterUser] = []
}

struct SpaceGuardBlock: Equatable {
    var desc: String = ""
    var item: [SpaceSupporterUser] = []
}

struct SpaceSupportersData: Equatable {
    var elec: SpaceElecBlock?
    var guardBlock: SpaceGuardBlock?
}

struct SpaceSupporterGroup: Equatable {
    let count: Int64
    let avatarUrls: [String]
}

enum SpaceSupporterPolicy {
    static func resolveSpaceSupporterGroups(data: SpaceSupportersData?) -> (SpaceSupporterGroup?, SpaceSupporterGroup?) {
        guard let data = data else { return (nil, nil) }
        return (resolveSpaceChargeGroup(block: data.elec), resolveSpaceGuardGroup(block: data.guardBlock))
    }

    static func resolveSpaceChargeGroup(block: SpaceElecBlock?) -> SpaceSupporterGroup? {
        let count = block?.total ?? 0
        if count <= 0 { return nil }
        let avatars = (block?.list ?? []).compactMap { user -> String? in
            let candidate = user.avatar.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? user.face : user.avatar
            return candidate.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : candidate
        }
        return SpaceSupporterGroup(count: count, avatarUrls: avatars)
    }

    static func resolveSpaceGuardGroup(block: SpaceGuardBlock?) -> SpaceSupporterGroup? {
        guard let block = block else { return nil }
        let regex = try? NSRegularExpression(pattern: "^\\d+")
        let range = NSRange(location: 0, length: (block.desc as NSString).length)
        let count = regex?.firstMatch(in: block.desc, range: range).flatMap { match -> Int64? in
            guard let r = Range(match.range, in: block.desc) else { return nil }
            return Int64(block.desc[r])
        } ?? 0
        if count <= 0 { return nil }
        let avatars = block.item.compactMap { user -> String? in
            let candidate = user.face.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? user.avatar : user.face
            return candidate.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : candidate
        }
        return SpaceSupporterGroup(count: count, avatarUrls: avatars)
    }
}