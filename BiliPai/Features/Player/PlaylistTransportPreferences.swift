import Foundation

/// 上游 PlaylistTransportPreferences.kt 的 Swift 对照：队列播放模式保存值与运行值分离。
enum PlayMode: Equatable { case sequential, loop, random }
struct RestoredPlayTransport: Equatable { let mode: PlayMode; let shuffle: Bool }
struct PlaylistTransportSelection: Equatable { let revision: Int64; let transport: RestoredPlayTransport }

final class PlaylistTransportPreferences {
    private var nextRevision: Int64 = 0
    private var savedRevision: Int64 = 0
    private(set) var saved = RestoredPlayTransport(mode: .sequential, shuffle: false)

    func request(transport: RestoredPlayTransport) -> PlaylistTransportSelection {
        nextRevision += 1
        return PlaylistTransportSelection(revision: nextRevision, transport: transport)
    }

    func commit(request: PlaylistTransportSelection, remember: Bool) -> Bool {
        guard remember, request.revision > savedRevision else { return false }
        savedRevision = request.revision
        saved = request.transport
        return true
    }

    func restore(transport: RestoredPlayTransport) {
        nextRevision += 1
        savedRevision = nextRevision
        saved = transport
    }
}