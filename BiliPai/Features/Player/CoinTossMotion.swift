import Foundation

/// 上游 CoinTossMotion.kt 的 Swift 对照：投币角色/箱体/硬币起落动画帧。
struct CoinTossFrame: Equatable {
    let characterLift: Float
    let boxLift: Float
    let coinLift: Float
    let coinAlpha: Float
    let thunderIndex: Int
}

enum CoinTossMotion {
    static func resolveCoinTossFrame(elapsedMs: Float, count: Int) -> CoinTossFrame {
        let time = min(max(elapsedMs, 0), 400)
        func bounce(_ start: Float) -> Float {
            if time < start { return 0 }
            if time < start + 50 { return (time - start) / 50 }
            if time < start + 100 { return (start + 100 - time) / 50 }
            return 0
        }
        let coinLift = min(max((time - 100) / 200, 0), 1) * 2
        let coinAlpha = 1 - min(max((time - 300) / 100, 0), 1)
        let thunderIndex: Int = (count == 2 && time >= 100 && time < 148) ? Int((time - 100) / 16) : -1
        return CoinTossFrame(characterLift: bounce(0) * 0.2, boxLift: bounce(100) * 0.2, coinLift: coinLift, coinAlpha: coinAlpha, thunderIndex: thunderIndex)
    }
}