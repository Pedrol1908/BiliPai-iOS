import Foundation

/// 上游 PlayerVolumeFadeController.kt 的 Swift 对照：定时关闭渐弱淡出与静音淡入（始终恢复/落到目标音量）。
protocol VolumeFadePlayer: AnyObject {
    var volume: Float { get set }
}

final class PlayerVolumeFadeController {
    private var activePlayer: VolumeFadePlayer?
    private var savedOriginalVolume: Float?
    private var fadeGeneration: Int64 = 0

    func originalVolumeFor(player: VolumeFadePlayer) -> Float? {
        guard activePlayer === player else { return nil }
        return savedOriginalVolume
    }

    func cancelAndRestore(player: VolumeFadePlayer? = nil) {
        guard let target = activePlayer else { return }
        if let player = player, target !== player { return }
        let original = savedOriginalVolume
        fadeGeneration += 1
        activePlayer = nil
        savedOriginalVolume = nil
        if let original = original { target.volume = original }
    }

    func fadeOutAndFinish(player: VolumeFadePlayer, fadeWindowMs: Int64, onFinish: () -> Void) async {
        if fadeWindowMs <= 0 {
            cancelAndRestore(player: player)
            onFinish()
            return
        }
        let originalVolume: Float
        if activePlayer === player, let saved = savedOriginalVolume { originalVolume = saved } else { originalVolume = min(max(player.volume, 0), 1) }
        fadeGeneration += 1
        let generation = fadeGeneration
        activePlayer = player
        savedOriginalVolume = originalVolume
        let startMs = Int64(Date().timeIntervalSince1970 * 1000)
        do {
            while fadeGeneration == generation {
                let elapsed = Int64(Date().timeIntervalSince1970 * 1000) - startMs
                if elapsed >= fadeWindowMs { break }
                let factor = SleepTimerFadePolicy.computeSleepTimerFadeVolumeFactor(elapsedFadeMs: elapsed, totalFadeMs: fadeWindowMs)
                player.volume = min(max(originalVolume * factor, 0), 1)
                let nextDelay = min(SLEEP_TIMER_FADE_STEP_MS, max(fadeWindowMs - elapsed, 16))
                try await Task.sleep(nanoseconds: UInt64(max(nextDelay, 1)) * 1_000_000)
            }
            if fadeGeneration != generation { return }
            player.volume = 0
            activePlayer = nil
            savedOriginalVolume = nil
            onFinish()
            try? await Task.sleep(nanoseconds: UInt64(SLEEP_TIMER_VOLUME_RESTORE_DELAY_MS) * 1_000_000)
            if activePlayer !== player { player.volume = originalVolume }
        } catch {
            if fadeGeneration == generation {
                activePlayer = nil
                savedOriginalVolume = nil
                player.volume = originalVolume
            }
        }
    }

    func fadeIn(player: VolumeFadePlayer, targetVolume: Float, durationMs: Int64) async {
        let safeTarget = min(max(targetVolume, 0), 1)
        if durationMs <= 0 || safeTarget <= 0.001 {
            cancelAndRestore(player: player)
            player.volume = safeTarget
            return
        }
        fadeGeneration += 1
        let generation = fadeGeneration
        activePlayer = player
        savedOriginalVolume = safeTarget
        player.volume = 0
        let startMs = Int64(Date().timeIntervalSince1970 * 1000)
        do {
            while fadeGeneration == generation {
                let elapsed = Int64(Date().timeIntervalSince1970 * 1000) - startMs
                if elapsed >= durationMs { break }
                let progress = min(max(Float(elapsed) / Float(durationMs), 0), 1)
                let curved = 1 - (1 - progress) * (1 - progress)
                player.volume = min(max(safeTarget * curved, 0), 1)
                let nextDelay = min(16, durationMs - elapsed)
                try await Task.sleep(nanoseconds: UInt64(max(nextDelay, 1)) * 1_000_000)
            }
            if fadeGeneration == generation {
                activePlayer = nil
                savedOriginalVolume = nil
                player.volume = safeTarget
            }
        } catch {
            if fadeGeneration == generation {
                activePlayer = nil
                savedOriginalVolume = nil
                player.volume = safeTarget
            }
        }
    }
}