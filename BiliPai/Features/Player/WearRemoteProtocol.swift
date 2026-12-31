import Foundation

/// 上游 wear/WearRemoteProtocol.kt 的 Swift 对照：手表远控协议常量、命令线值、播放状态快照 JSON 编解码与倍速循环。
let WEAR_PATH_COMMAND = "/bilipai/wear/command"
let WEAR_PATH_STATE = "/bilipai/wear/state"
let WEAR_SEEK_STEP_MS: Int64 = 15_000
let WEAR_SPEED_STEPS: [Float] = [1.0, 1.25, 1.5, 2.0]

enum WearRemoteCommand: String, CaseIterable, Equatable {
    case togglePlay = "toggle_play"
    case seekForward15s = "seek_forward_15s"
    case seekBackward15s = "seek_backward_15s"
    case nextItem = "next_item"
    case previousItem = "previous_item"
    case cycleSpeed = "cycle_speed"
    case requestState = "request_state"

    var wireValue: String { rawValue }

    static func fromWire(_ raw: String?) -> WearRemoteCommand? {
        guard let trimmed = raw?.trimmingCharacters(in: .whitespacesAndNewlines) else { return nil }
        return WearRemoteCommand.allCases.first { $0.wireValue == trimmed }
    }
}

struct WearPlaybackStateSnapshot: Equatable, Codable {
    var title: String = ""
    var author: String = ""
    var playing: Bool = false
    var positionMs: Int64 = 0
    var durationMs: Int64 = 0
    var speed: Float = 1.0
    var canPrevious: Bool = false
    var canNext: Bool = false
    var hasActiveMedia: Bool = false
    var locked: Bool = false

    enum CodingKeys: String, CodingKey {
        case title, author, playing, positionMs, durationMs, speed, canPrevious, canNext, hasActiveMedia, locked
    }

    init(title: String = "", author: String = "", playing: Bool = false, positionMs: Int64 = 0, durationMs: Int64 = 0, speed: Float = 1.0, canPrevious: Bool = false, canNext: Bool = false, hasActiveMedia: Bool = false, locked: Bool = false) {
        self.title = title
        self.author = author
        self.playing = playing
        self.positionMs = max(positionMs, 0)
        self.durationMs = max(durationMs, 0)
        self.speed = min(max(speed, 0.25), 4.0)
        self.canPrevious = canPrevious
        self.canNext = canNext
        self.hasActiveMedia = hasActiveMedia
        self.locked = locked
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        title = try container.decodeIfPresent(String.self, forKey: .title) ?? ""
        author = try container.decodeIfPresent(String.self, forKey: .author) ?? ""
        playing = try container.decodeIfPresent(Bool.self, forKey: .playing) ?? false
        positionMs = max(try container.decodeIfPresent(Int64.self, forKey: .positionMs) ?? 0, 0)
        durationMs = max(try container.decodeIfPresent(Int64.self, forKey: .durationMs) ?? 0, 0)
        let rawSpeed = try container.decodeIfPresent(Float.self, forKey: .speed) ?? 1.0
        speed = min(max(rawSpeed, 0.25), 4.0)
        canPrevious = try container.decodeIfPresent(Bool.self, forKey: .canPrevious) ?? false
        canNext = try container.decodeIfPresent(Bool.self, forKey: .canNext) ?? false
        hasActiveMedia = try container.decodeIfPresent(Bool.self, forKey: .hasActiveMedia) ?? false
        locked = try container.decodeIfPresent(Bool.self, forKey: .locked) ?? false
    }

    func toJsonBytes() -> Data {
        let object: [String: Any] = [
            "title": title,
            "author": author,
            "playing": playing,
            "positionMs": max(positionMs, 0),
            "durationMs": max(durationMs, 0),
            "speed": Double(speed),
            "canPrevious": canPrevious,
            "canNext": canNext,
            "hasActiveMedia": hasActiveMedia,
            "locked": locked
        ]
        return (try? JSONSerialization.data(withJSONObject: object, options: [])) ?? Data()
    }

    static func fromJsonBytes(_ bytes: Data) -> WearPlaybackStateSnapshot? {
        guard let object = try? JSONSerialization.jsonObject(with: bytes) as? [String: Any] else { return nil }
        let rawSpeed = Float((object["speed"] as? NSNumber)?.doubleValue ?? 1.0)
        return WearPlaybackStateSnapshot(
            title: object["title"] as? String ?? "",
            author: object["author"] as? String ?? "",
            playing: object["playing"] as? Bool ?? false,
            positionMs: max((object["positionMs"] as? NSNumber)?.int64Value ?? 0, 0),
            durationMs: max((object["durationMs"] as? NSNumber)?.int64Value ?? 0, 0),
            speed: min(max(rawSpeed, 0.25), 4.0),
            canPrevious: object["canPrevious"] as? Bool ?? false,
            canNext: object["canNext"] as? Bool ?? false,
            hasActiveMedia: object["hasActiveMedia"] as? Bool ?? false,
            locked: object["locked"] as? Bool ?? false
        )
    }
}

func resolveNextWearPlaybackSpeed(currentSpeed: Float) -> Float {
    let currentIndex = WEAR_SPEED_STEPS.firstIndex { abs($0 - currentSpeed) < 0.05 }
    let nextIndex = currentIndex.map { ($0 + 1) % WEAR_SPEED_STEPS.count } ?? 0
    return WEAR_SPEED_STEPS[nextIndex]
}