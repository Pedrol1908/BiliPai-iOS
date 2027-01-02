import Foundation

/// 上游 live/LiveListScreen.kt 的 Swift 对照：直播列表（封面三级回退 preferFirstFrame 顺序、systemCover 空回退 keyframe、分区下标 0 推荐/1 关注/其余 = areaEntries 下标 + 2、分类缓存键与排序标签选项/选中回退）。
let LIVE_HOME_CATEGORY_KEY = "live_categories"

struct LiveRoomItemSpec: Equatable {
    let roomId: Int64
    let title: String
    let cover: String
    let systemCover: String
    let uname: String
    let face: String
    let online: Int
    let areaName: String
    let parentAreaName: String
    let liveStatus: Int
    let uid: Int64
    let viewerText: String
}

enum LiveSelectedAreaKindSpec: Equatable {
    case recommend
    case follow
    case area(entryIndex: Int)
}

struct LiveSortTagSpec: Equatable {
    let sortType: String
    let name: String
}

struct LiveSortTagOptionSpec: Equatable {
    let value: String
    let label: String
}

func resolveLiveRoomCoverSpec(preferFirstFrame: Bool, systemCover: String, cover: String, face: String) -> String {
    let ordered = preferFirstFrame ? [systemCover, cover, face] : [cover, systemCover, face]
    return ordered.first { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty } ?? ""
}

func resolveLiveRoomSystemCoverSpec(systemCover: String, keyframe: String) -> String {
    systemCover.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? keyframe : systemCover
}

func resolveLiveRoomViewerTextSpec(watchedShowTextLarge: String?) -> String {
    watchedShowTextLarge ?? ""
}

func resolveLiveSelectedAreaKindSpec(selectedAreaIndex: Int) -> LiveSelectedAreaKindSpec {
    if selectedAreaIndex == 0 { return .recommend }
    if selectedAreaIndex == 1 { return .follow }
    return .area(entryIndex: selectedAreaIndex - 2)
}

func resolveLiveSortTagOptionsSpec(tags: [LiveSortTagSpec]) -> [LiveSortTagOptionSpec] {
    tags.map { tag in
        let label = tag.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? tag.sortType : tag.name
        return LiveSortTagOptionSpec(value: tag.sortType, label: label)
    }
}

func resolveLiveSortTagSelectedValueSpec(selectedSortType: String?, options: [LiveSortTagOptionSpec]) -> String? {
    if let selected = selectedSortType, options.contains(where: { $0.value == selected }) { return selected }
    return options.first?.value
}

func normalizeLiveSortTagSelectionSpec(_ raw: String) -> String? {
    raw.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : raw
}