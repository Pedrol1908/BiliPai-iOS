import Foundation

enum LocalRepeatMode {
    case off
    case all
    case one
}

struct LocalAudioTrack: Identifiable, Equatable {
    let id: String
    let url: URL
    let fileName: String
    let title: String
    let artist: String
    let album: String
    let duration: TimeInterval
    let artworkData: Data?
    let lyrics: String?

    var displayTitle: String { title.isEmpty ? fileName : title }
    var displayArtist: String { artist.isEmpty ? "未知艺术家" : artist }
}
