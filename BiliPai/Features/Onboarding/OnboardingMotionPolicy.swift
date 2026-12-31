import Foundation

/// 上游 OnboardingMotionPolicy.kt 的 Swift 对照：引导页动效规格与页数。
struct OnboardingPagerMotionSpec: Equatable { let minScale: Float; let minAlpha: Float }
struct OnboardingFloatingMotionSpec: Equatable { let translationYPx: Float; let durationMillis: Int }
struct OnboardingHaloMotionSpec: Equatable { let minScale: Float; let maxScale: Float; let durationMillis: Int }
struct OnboardingCardMotionSpec: Equatable { let selectedScale: Float; let unselectedScale: Float; let durationMillis: Int }
struct OnboardingMotionSpec: Equatable {
    let pager: OnboardingPagerMotionSpec
    let floating: OnboardingFloatingMotionSpec
    let halo: OnboardingHaloMotionSpec
    let card: OnboardingCardMotionSpec
}

enum OnboardingMotionPolicy {
    static func resolveMotionSpec(reduceMotion: Bool) -> OnboardingMotionSpec {
        if reduceMotion {
            return OnboardingMotionSpec(
                pager: OnboardingPagerMotionSpec(minScale: 1, minAlpha: 1),
                floating: OnboardingFloatingMotionSpec(translationYPx: 0, durationMillis: 0),
                halo: OnboardingHaloMotionSpec(minScale: 1, maxScale: 1, durationMillis: 0),
                card: OnboardingCardMotionSpec(selectedScale: 1, unselectedScale: 1, durationMillis: 0)
            )
        }
        return OnboardingMotionSpec(
            pager: OnboardingPagerMotionSpec(minScale: 0.92, minAlpha: 0.36),
            floating: OnboardingFloatingMotionSpec(translationYPx: 8, durationMillis: 2800),
            halo: OnboardingHaloMotionSpec(minScale: 0.9, maxScale: 1.08, durationMillis: 1800),
            card: OnboardingCardMotionSpec(selectedScale: 1.02, unselectedScale: 1, durationMillis: 180)
        )
    }

    static func resolvePageCount() -> Int { 5 }

    static func resolveLastPageIndex(pageCount: Int = resolvePageCount()) -> Int {
        max(pageCount - 1, 0)
    }
}
