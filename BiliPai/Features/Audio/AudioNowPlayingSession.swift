import Foundation
import SwiftUI

/// 上游 AudioNowPlayingSession.kt 的 Swift 对照：当前听歌/听视频会话状态与悬浮条可见性/封面主色。
final class AudioNowPlayingSession: ObservableObject {
    static let shared = AudioNowPlayingSession()
    @Published private(set) var active = false
    @Published private(set) var preferAudioModeReturn = false
    @Published private(set) var barOverlayVisible = false
    @Published private(set) var immersiveBackdropColor: Color?
    private init() {}

    func publishBarOverlayVisible(_ visible: Bool) { barOverlayVisible = visible }
    func publishImmersiveBackdropColor(_ color: Color?) { immersiveBackdropColor = color }
    func markListening(preferAudioMode: Bool? = nil) {
        if let preferAudioMode { preferAudioModeReturn = preferAudioMode }
        active = true
    }
    func dismiss() { active = false; preferAudioModeReturn = false }
}