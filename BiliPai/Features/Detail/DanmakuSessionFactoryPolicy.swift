import Foundation

/// 上游 video/danmaku/DanmakuSessionFactory.kt 的 Swift 对照：按播放身份复用弹幕会话、引用计数、空闲 15 秒释放与最多保留 2 个空闲会话。
let DANMAKU_SESSION_IDLE_RETENTION_MS: Int64 = 15_000
let DANMAKU_SESSION_MAX_IDLE_SESSIONS = 2

struct DanmakuSessionIdentity: Equatable {
    var cid: Int64
    var playbackInstanceId: Int
}

private struct DanmakuSessionEntry {
    var managerId: Int
    var owners: Int
}

final class DanmakuSessionPool {
    private var sessions: [String: DanmakuSessionEntry] = [:]
    private var nextManagerId = 1

    var count: Int { sessions.count }

    /// 返回 managerId；首次创建时绑定 playbackInstanceId = identity.hashValue。
    func acquire(playbackIdentity: String) -> Int {
        if var entry = sessions[playbackIdentity] {
            entry.owners += 1
            sessions[playbackIdentity] = entry
            return entry.managerId
        }
        let id = nextManagerId; nextManagerId += 1
        sessions[playbackIdentity] = DanmakuSessionEntry(managerId: id, owners: 1)
        return id
    }

    /// 释放引用；归零后进入空闲保留（由调用方在 15 秒后触发 reap）。
    func release(playbackIdentity: String, managerId: Int) -> Bool {
        guard var entry = sessions[playbackIdentity], entry.managerId == managerId, entry.owners > 0 else { return false }
        entry.owners -= 1
        sessions[playbackIdentity] = entry
        return entry.owners == 0
    }

    /// 清理空闲会话：引用为 0 的条目按超时移除；保留中的空闲会话超过 maxIdle 时移除最早项。
    func reapIdleSessions(expiredIds: Set<String>, maxIdleSessions: Int = DANMAKU_SESSION_MAX_IDLE_SESSIONS) {
        for id in expiredIds { if let entry = sessions[id], entry.owners == 0 { sessions.removeValue(forKey: id) } }
        let idle = sessions.filter { $0.value.owners == 0 }.map { $0.key }
        if idle.count > maxIdleSessions {
            for id in idle.prefix(idle.count - maxIdleSessions) { sessions.removeValue(forKey: id) }
        }
    }

    func managersForBackgroundCleanup() -> [Int] { sessions.values.map { $0.managerId } }

    func clear() { sessions.removeAll() }
}

func resolveDanmakuSessionIdentity(cid: Int64, playbackInstanceId: Int) -> DanmakuSessionIdentity {
    DanmakuSessionIdentity(cid: cid, playbackInstanceId: playbackInstanceId)
}