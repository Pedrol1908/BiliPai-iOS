import Foundation

/// 上游 settings/diagnostics/ProcessMemoryScreen.kt 的 Swift 对照：实时内存占用页（diagnostics.process_memory 设置键、250dp 图例最小宽、浅/深 7 色分类色板与占比计算）。
let PROCESS_MEMORY_DIAGNOSTICS_SETTING_ID = "diagnostics.process_memory"
let PROCESS_MEMORY_DIAGNOSTICS_TITLE = "实时内存占用"
let PROCESS_MEMORY_LEGEND_MIN_WIDTH_DP: Float = 250
let PROCESS_MEMORY_LIGHT_CATEGORY_HEX: [UInt32] = [0x2A78D6, 0xEB6834, 0x1BAF7A, 0xEDA100, 0xE87BA4, 0x6250D6, 0x008300]
let PROCESS_MEMORY_DARK_CATEGORY_HEX: [UInt32] = [0x3987E5, 0xD95926, 0x199E70, 0xC98500, 0xD55181, 0x9085E9, 0x008300]

struct ProcessMemoryCategorySpec: Equatable { var name: String; var bytes: Int64 }

func resolveProcessMemoryLegendColumns(availableWidthDp: Float, minItemWidthDp: Float = PROCESS_MEMORY_LEGEND_MIN_WIDTH_DP) -> Int {
    max(Int(availableWidthDp / max(minItemWidthDp, 1)), 1)
}

func resolveProcessMemoryCategoryShares(_ categories: [ProcessMemoryCategorySpec]) -> [Float] {
    let total = categories.reduce(Int64(0)) { $0 + max($1.bytes, 0) }
    guard total > 0 else { return categories.map { _ in 0 } }
    return categories.map { Float(Double(max($0.bytes, 0)) / Double(total)) }
}

func processMemoryCategoryColorHex(isDark: Bool, index: Int) -> UInt32 {
    let palette = isDark ? PROCESS_MEMORY_DARK_CATEGORY_HEX : PROCESS_MEMORY_LIGHT_CATEGORY_HEX
    return palette[index % palette.count]
}