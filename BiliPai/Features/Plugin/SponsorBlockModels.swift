import Foundation

/// 上游 core-data SponsorBlockModels.kt 的 Swift 对照：SponsorBlock 类别/动作/来源常量、片段与进度标记模型。
enum SponsorCategory {
    static let sponsor = "sponsor"
    static let selfpromo = "selfpromo"
    static let intro = "intro"
    static let outro = "outro"
    static let interaction = "interaction"
    static let preview = "preview"
    static let filler = "filler"
    static let poiHighlight = "poi_highlight"
    static let exclusiveAccess = "exclusive_access"
    static let padding = "padding"
    static let musicOfftopic = "music_offtopic"
    static let jumpscare = "jumpscare"
    static let aigcVoiceover = "aigc_voiceover"
    static let aigcScript = "aigc_script"
    static let aigcVideo = "aigc_video"
    static let aigcOverall = "aigc_overall"

    static let aigcCategories = [aigcVoiceover, aigcScript, aigcVideo, aigcOverall]
    static let allSkipCategories = [sponsor, selfpromo, intro, outro, interaction, preview, filler]
    static let allCategories = [sponsor, selfpromo, exclusiveAccess, interaction, poiHighlight, intro, outro, preview, padding, filler, musicOfftopic, jumpscare] + aigcCategories

    static func getSponsorVideoLabelTitle(_ category: String) -> String {
        switch category {
        case sponsor: return "赞助/恰饭"
        case selfpromo: return "无偿/自我推广"
        case exclusiveAccess: return "独家访问/抢先体验"
        case interaction: return "三连/互动提醒"
        case poiHighlight: return "精彩时刻/重点"
        case intro: return "过场/开场动画"
        case outro: return "鸣谢/结束画面"
        case preview: return "回顾/概要"
        case padding: return "填充内容/前黑/后黑"
        case filler: return "离题闲聊/玩笑"
        case musicOfftopic: return "音乐:非音乐部分"
        default: return getCategoryName(category)
        }
    }

    static func getCategoryName(_ category: String) -> String {
        switch category {
        case sponsor: return "广告/恰饭"
        case selfpromo: return "自我推广"
        case intro: return "开场动画"
        case outro: return "片尾动画"
        case interaction: return "互动提示"
        case preview: return "预告/回顾"
        case filler: return "无关片段"
        case poiHighlight: return "精彩片段"
        case exclusiveAccess: return "独家访问/抢先体验"
        case padding: return "填充内容"
        case musicOfftopic: return "音乐：非音乐部分"
        case jumpscare: return "惊吓片段"
        case aigcVoiceover: return "AI 配音"
        case aigcScript: return "AI 文案"
        case aigcVideo: return "AI 画面"
        case aigcOverall: return "AI 整体生成"
        default: return category
        }
    }
}

enum SponsorActionType {
    static let skip = "skip"
    static let mute = "mute"
    static let full = "full"
    static let poi = "poi"
}

enum SponsorBlockMarkerMode: String, Codable, CaseIterable, Equatable {
    case off = "OFF"
    case sponsorOnly = "SPONSOR_ONLY"
    case allSkippable = "ALL_SKIPPABLE"
    var displayLabel: String { switch self { case .off: return "关闭"; case .sponsorOnly: return "仅恰饭"; case .allSkippable: return "全部可跳过" } }
}

func resolveSponsorBlockMarkerMode(_ rawValue: String?) -> SponsorBlockMarkerMode {
    guard let rawValue else { return .sponsorOnly }
    return SponsorBlockMarkerMode.allCases.first { $0.rawValue.caseInsensitiveCompare(rawValue) == .orderedSame } ?? .sponsorOnly
}

enum SponsorSegmentSource {
    static let remote = "remote"
    static let localManual = "local_manual"
    static let localConfirmed = "local_confirmed"
    static let localUpRule = "local_up_rule"
    static let localCommunityBackup = "local_community_backup"
    static let localChapter = "local_chapter"
    static let localAiSummary = "local_ai_summary"
    static let localComment = "local_comment"
    static let localSubtitle = "local_subtitle"
    static let localDanmaku = "local_danmaku"
    static func isLocalSource(_ source: String) -> Bool { source != remote }
    static func isEditableLocalSource(_ source: String) -> Bool { source == localManual || source == localConfirmed }
    static func displayLabel(_ source: String) -> String {
        switch source {
        case remote: return "社区服务器"
        case localManual: return "本地手标"
        case localConfirmed: return "本地已确认"
        case localUpRule: return "UP 固定规则"
        case localCommunityBackup: return "社区备份"
        case localChapter: return "视频章节"
        case localAiSummary: return "AI 总结"
        case localComment: return "评论指路"
        case localSubtitle: return "字幕识别"
        case localDanmaku: return "弹幕线索"
        default: return "本地识别"
        }
    }
}

struct SponsorSegment: Codable, Equatable {
    var segment: [Float]
    var UUID: String
    var category: String
    var actionType: String = SponsorActionType.skip
    var locked: Int = 0
    var votes: Int = 0
    var videoDuration: Float = 0
    var source: String = SponsorSegmentSource.remote
    var confidence: Float = 1
    var note: String = ""
    var remoteServerBaseUrl: String? = nil

    var startTime: Float { segment.count > 0 ? segment[0] : 0 }
    var endTime: Float { segment.count > 1 ? segment[1] : 0 }
    var startTimeMs: Int64 { Int64(startTime * 1000) }
    var endTimeMs: Int64 { Int64(endTime * 1000) }
    var duration: Float { endTime - startTime }
    var categoryName: String { SponsorCategory.getCategoryName(category) }
    var sourceDisplayLabel: String { SponsorSegmentSource.displayLabel(source) }
    var isLocal: Bool { SponsorSegmentSource.isLocalSource(source) }
    var isSkipType: Bool { actionType == SponsorActionType.skip }
    var isMuteType: Bool { actionType == SponsorActionType.mute }
    var isMarkerOnlyType: Bool { actionType == SponsorActionType.full || actionType == SponsorActionType.poi }
}

struct SponsorProgressMarker: Equatable {
    let segmentId: String
    let category: String
    let startTimeMs: Int64
    let endTimeMs: Int64
    var colorHex: String? = nil
    var source: String = SponsorSegmentSource.remote
    var note: String = ""
    var actionType: String = SponsorActionType.skip
    var remoteServerBaseUrl: String? = nil
    var isLocal: Bool { SponsorSegmentSource.isLocalSource(source) }
    var sourceDisplayLabel: String { SponsorSegmentSource.displayLabel(source) }
}