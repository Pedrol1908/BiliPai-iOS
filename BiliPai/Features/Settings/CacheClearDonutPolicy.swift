import Foundation

/// 上游 settings/ui/CacheClearDonut.kt 的 Swift 对照：缓存清理环形图（浅/深 9 色分类色板、完成渐变 2 色、与当前着色不同的轮换下标重排）。
let CACHE_CLEAR_LIGHT_PALETTE_HEX: [UInt32] = [0x61C752, 0xE3B727, 0x58A8ED, 0x7F79F3, 0xF28C39, 0x34B3C1, 0x327FE5, 0xE05356, 0x9ED448]
let CACHE_CLEAR_DARK_PALETTE_HEX: [UInt32] = [0x3DC23F, 0xDEAC1F, 0x3C78EC, 0x875CE5, 0xF28C39, 0x2EB8C6, 0x529FFF, 0xF34C44, 0x8FCF39]
let CACHE_CLEAR_COMPLETE_GRADIENT_HEX: [UInt32] = [0x6ED556, 0x41BA71]

func resolveShuffledCacheColorIndicesSpec(count: Int, paletteSize: Int, current: [Int]) -> [Int] {
    if count <= 0 || paletteSize <= 0 { return [] }
    for offset in 1...3 {
        let candidate = (0..<count).map { index in (index + offset) % paletteSize }
        if candidate != current { return candidate }
    }
    return (0..<count).map { index in ((current.count > index ? current[index] : index) + 1) % paletteSize }
}

func resolveCacheClearPaletteSpec(isDarkTheme: Bool) -> [UInt32] { isDarkTheme ? CACHE_CLEAR_DARK_PALETTE_HEX : CACHE_CLEAR_LIGHT_PALETTE_HEX }