import Foundation

/// 上游 audio/screen/MusicPlayerIcons.kt 的 Swift 对照：音乐播放器自绘图标规格（24dp 视口与圆角剪影、光学居中播放三角与双胶囊暂停）。
struct MusicPlayerIconSpec: Equatable {
    var name: String
    var viewportSizeDp: Float = 24
    var corneredSilhouette: Bool = true
    var opticalCenterShift: Bool
}

let MUSIC_PLAYER_ICON_SPECS: [MusicPlayerIconSpec] = [
    MusicPlayerIconSpec(name: "MusicPlayer.Play", opticalCenterShift: true),
    MusicPlayerIconSpec(name: "MusicPlayer.Pause", opticalCenterShift: false),
]

func resolveMusicPlayerIconSpec(named name: String) -> MusicPlayerIconSpec {
    MUSIC_PLAYER_ICON_SPECS.first(where: { $0.name == name }) ?? MusicPlayerIconSpec(name: name, opticalCenterShift: false)
}