import Foundation

/// 上游 BatchDownloadSelectionPolicy.kt 的 Swift 对照。
struct BatchDownloadCandidate: Identifiable, Equatable {
    let id: String
    var selected: Bool
    let title: String

    init(id: String, selected: Bool = false, title: String = "") {
        self.id = id
        self.selected = selected
        self.title = title
    }
}

enum BatchDownloadSelectionPolicy {
    static func selectAll(_ candidates: [BatchDownloadCandidate]) -> [BatchDownloadCandidate] {
        candidates.map { candidate in
            var copy = candidate; copy.selected = true; return copy
        }
    }

    static func invertSelection(_ candidates: [BatchDownloadCandidate]) -> [BatchDownloadCandidate] {
        candidates.map { candidate in
            var copy = candidate; copy.selected = !candidate.selected; return copy
        }
    }

    static func selectOnlyUndownloaded(_ candidates: [BatchDownloadCandidate], downloadedIds: Set<String>) -> [BatchDownloadCandidate] {
        candidates.map { candidate in
            var copy = candidate; copy.selected = !downloadedIds.contains(candidate.id); return copy
        }
    }

    static func canConfirm(_ candidates: [BatchDownloadCandidate]) -> Bool {
        candidates.contains { $0.selected }
    }
}
