import Foundation

/// 上游 audio/screen/MusicDetailScreen.kt 的 Swift 对照：AU 音频入口（按 sid 加载曲目、页面活跃才订阅/刷新；播放器由全局 MiniPlayerManager 持有，离开页面继续播放）。
struct MusicDetailScreenSpec: Equatable {
    var sid: Int64
    var pageActive: Bool
    var miniPlayerRetainsPlaybackAfterLeave: Bool = true
    var loadsWhenActive: Bool
}

func resolveMusicDetailScreenSpec(sid: Int64, pageActive: Bool) -> MusicDetailScreenSpec {
    MusicDetailScreenSpec(sid: sid, pageActive: pageActive, loadsWhenActive: pageActive && sid > 0)
}

func shouldPauseAudioPlaybackOnMusicDetailLeave() -> Bool { false }
func shouldLoadMusicDetailForValidId(_ sid: Int64) -> Bool { sid > 0 }