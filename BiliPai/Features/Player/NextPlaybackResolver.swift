import Foundation

/// 上游 NextPlaybackResolver.kt 的 Swift 对照：外部队列屏蔽合集、顺序播放下一/上一来源、音频策略与导航目标。
enum NextPlaybackExternalSource: Equatable {
    case unknown, space, none, favorite, watchLater, other
}

enum AudioNextPlaybackStrategy: Equatable {
    case playExternalPlaylist, pageThenSeasonThenRelated
}

enum PlayInOrderNextSource: Equatable {
    case pageOrSeason, playlist, none
}

enum PlaybackNavigationTarget: Equatable {
    case pageOrSeason, playlist, directQueue
}

enum NextPlaybackResolver {
    static func shouldExternalPlaylistBlockSeason(isExternalPlaylist: Bool, externalPlaylistSource: NextPlaybackExternalSource = .unknown) -> Bool {
        isExternalPlaylist && externalPlaylistSource != .space && externalPlaylistSource != .none
    }

    private static func resolvePlayInOrderSource(isExternalPlaylist: Bool, externalPlaylistSource: NextPlaybackExternalSource, hasPageTarget: Bool, hasSeasonTarget: Bool, hasPlaylistTarget: Bool) -> PlayInOrderNextSource {
        let blocksSeason = shouldExternalPlaylistBlockSeason(isExternalPlaylist: isExternalPlaylist, externalPlaylistSource: externalPlaylistSource)
        if hasPageTarget { return .pageOrSeason }
        if !blocksSeason && hasSeasonTarget { return .pageOrSeason }
        if hasPlaylistTarget { return .playlist }
        return .none
    }

    static func resolvePlayInOrderNextSource(isExternalPlaylist: Bool, hasNextPage: Bool, hasNextSeasonEpisode: Bool, hasNextPlaylistItem: Bool, externalPlaylistSource: NextPlaybackExternalSource = .unknown) -> PlayInOrderNextSource {
        resolvePlayInOrderSource(isExternalPlaylist: isExternalPlaylist, externalPlaylistSource: externalPlaylistSource, hasPageTarget: hasNextPage, hasSeasonTarget: hasNextSeasonEpisode, hasPlaylistTarget: hasNextPlaylistItem)
    }

    static func resolvePlayInOrderPreviousSource(isExternalPlaylist: Bool, hasPreviousPage: Bool, hasPreviousSeasonEpisode: Bool, hasPreviousPlaylistItem: Bool, externalPlaylistSource: NextPlaybackExternalSource = .unknown) -> PlayInOrderNextSource {
        resolvePlayInOrderSource(isExternalPlaylist: isExternalPlaylist, externalPlaylistSource: externalPlaylistSource, hasPageTarget: hasPreviousPage, hasSeasonTarget: hasPreviousSeasonEpisode, hasPlaylistTarget: hasPreviousPlaylistItem)
    }

    static func resolveAudioNextPlaybackStrategy(isExternalPlaylist: Bool, externalPlaylistSource: NextPlaybackExternalSource) -> AudioNextPlaybackStrategy {
        if !shouldExternalPlaylistBlockSeason(isExternalPlaylist: isExternalPlaylist, externalPlaylistSource: externalPlaylistSource) { return .pageThenSeasonThenRelated }
        return .playExternalPlaylist
    }

    static func resolvePlaybackNavigationTargets(strategy: AudioNextPlaybackStrategy, hasPageTarget: Bool, hasSeasonTarget: Bool, hasPlaylistTarget: Bool) -> [PlaybackNavigationTarget] {
        if strategy == .playExternalPlaylist {
            if hasPageTarget { return [.pageOrSeason] }
            if hasPlaylistTarget { return [.playlist] }
            return []
        }
        var result: [PlaybackNavigationTarget] = []
        if hasPageTarget || hasSeasonTarget { result.append(.pageOrSeason) }
        if hasPlaylistTarget { result.append(.playlist) }
        result.append(.directQueue)
        return result
    }
}