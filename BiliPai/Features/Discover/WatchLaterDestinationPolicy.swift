import Foundation

/// 上游 list/WatchLaterDestinationDialog.kt 的 Swift 对照：稍后再看存放位置选择（官方/指定收藏夹、读取/保存失败文案、账号切换时丢弃旧结果）。
enum WatchLaterDestinationError: Error, Equatable {
    case readFailed, saveFailed, accountChanged

    var message: String {
        switch self {
        case .readFailed: return "读取稍后再看存放位置失败"
        case .saveFailed: return "保存稍后再看存放位置失败"
        case .accountChanged: return "账号已切换"
        }
    }
}

struct WatchLaterDestinationState: Equatable {
    var currentDestinationId: Int64? = nil
    var busy: Bool = true
    var failure: String? = nil
    var identity: String = ""
}

func canSelectWatchLaterDestination(_ state: WatchLaterDestinationState) -> Bool { !state.busy }

func resolveWatchLaterCurrentFolderId(folderId: Int64?) -> Int64? {
    guard let id = folderId, id > 0 else { return nil }
    return id
}

func applyWatchLaterDestinationReadResult(_ state: inout WatchLaterDestinationState, result: Result<Int64?, WatchLaterDestinationError>) {
    switch result {
    case .success(let id): state.currentDestinationId = id; state.failure = nil
    case .failure(let error): state.failure = error.message
    }
    state.busy = false
}

func applyWatchLaterDestinationSaveResult(_ state: inout WatchLaterDestinationState, destinationId: Int64?, result: Result<Void, WatchLaterDestinationError>, identityStillCurrent: Bool) -> Bool {
    if !identityStillCurrent { state.busy = false; return true }
    switch result {
    case .success: state.currentDestinationId = destinationId; state.failure = nil; state.busy = false; return true
    case .failure(let error): state.failure = error.message; state.busy = false; return false
    }
}