import Foundation

/// 上游 video/screen/IntroReadingPosition.kt 的 Swift 对照：简介阅读位置记录、标题行内偏移换算与跨宿主恢复决策。
enum IntroHost: Int, Equatable {
    case inline = 0
    case tabletTitle = 1
    case tabletPreview = 3

    var descriptionIndex: Int { rawValue }
}

struct IntroLine: Equatable {
    let character: Int
    let clippedPx: Float
}

/// 坐标与排版结果只属于本次列表挂载；跨布局只保留字符位置和行内偏移。
final class IntroReadingPositionState {
    var source: IntroHost?
    var line: IntroLine?
    var index: Int = 0
    var offset: Int = 0
    var titleOffset: Int?
    /// 双栏同时显示简介和推荐时，最后操作的列表决定单栏的落点。
    var tabletIntroSelected: Bool = false
    var expansion: Bool?

    init(expansion: Bool? = nil) {
        self.expansion = expansion
    }

    func capture(host: IntroHost, listIndex: Int, listOffset: Int, titleOffset: Int?, line: IntroLine?, expanded: Bool) {
        let inline = host == .inline
        if inline { tabletIntroSelected = false }
        guard inline || tabletIntroSelected else { return }
        source = host
        index = listIndex
        let titleTop = self.titleOffset ?? Int.max
        offset = (inline && listOffset >= titleTop) ? 0 : listOffset
        self.titleOffset = titleOffset
        self.line = (listIndex == host.descriptionIndex && expanded) ? line : nil
    }
}

struct IntroTextLayoutState: Equatable {
    let host: IntroHost
    var titleTop: Int?
    var titleHeight: Int = 0
    var top: Float?

    func titleOffset(index: Int, offset: Int) -> Int? {
        if host != .inline { return index == 1 ? offset : nil }
        guard let start = titleTop else { return nil }
        let end = top.map { Int($0.rounded()) } ?? (start + titleHeight)
        guard index == 0, offset >= start, offset < end else { return nil }
        return offset - start
    }
}

enum IntroRestoreTarget: Equatable {
    case none
    case restoreDescriptionLine(descriptionIndex: Int, offset: Int?)
    case restoreTitle(inlineIndex: Int, offset: Int?)
    case scrollTitle(index: Int, offset: Int)
    case scrollPosition(index: Int, offset: Int)
    case scrollToTop
}

func resolveIntroRestoreTarget(position: IntroReadingPositionState, host: IntroHost, expanded: Bool, lineOffset: Int?, titleOffsetForCurrentHost: Int?, titleTop: Int?) -> IntroRestoreTarget {
    guard let source = position.source else { return .none }
    let inline = host == .inline
    if inline && (!position.tabletIntroSelected || source == host) { return .none }
    if source == .inline && position.index != 0 { return .none }
    if let line = position.line, expanded {
        return .restoreDescriptionLine(descriptionIndex: host.descriptionIndex, offset: lineOffset)
    }
    if let titleOffset = position.titleOffset, inline {
        let offset = titleTop.map { $0 + titleOffset }
        return .restoreTitle(inlineIndex: 0, offset: offset)
    }
    if let titleOffset = position.titleOffset, source == .inline {
        return .scrollTitle(index: 1, offset: titleOffset)
    }
    if source == host || position.index == 0 {
        return .scrollPosition(index: position.index, offset: position.offset)
    }
    if inline { return .scrollToTop }
    return .none
}