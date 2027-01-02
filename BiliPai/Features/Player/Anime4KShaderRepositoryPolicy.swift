import Foundation

/// 上游 anime4k/gl/Anime4KShaderRepository.kt 的 Swift 对照：Kazumi 效率档/质量档 shader 文件清单与资源路径解析。
struct Anime4KShaderFileSpec: Equatable {
    var name: String
    var passes: [String] = []
}

struct Anime4KShaderRepositoryPolicy {
    static let resourcesDirectory = "anime4k"

    static func resolveAnime4KShaderFiles(chain: Anime4KShaderChain) -> [String] {
        switch chain {
        case .kazumiEfficiency:
            return ["Anime4K_Clamp_Highlights.glsl", "Anime4K_Restore_CNN_M.glsl", "Anime4K_Restore_CNN_S.glsl", "Anime4K_Upscale_CNN_x2_M.glsl", "Anime4K_AutoDownscalePre_x2.glsl", "Anime4K_AutoDownscalePre_x4.glsl", "Anime4K_Upscale_CNN_x2_S.glsl"]
        case .kazumiQuality:
            return ["Anime4K_Clamp_Highlights.glsl", "Anime4K_Restore_CNN_VL.glsl", "Anime4K_Upscale_CNN_x2_VL.glsl", "Anime4K_AutoDownscalePre_x2.glsl", "Anime4K_AutoDownscalePre_x4.glsl", "Anime4K_Upscale_CNN_x2_M.glsl"]
        }
    }

    static func resourcePath(for fileName: String) -> String { "\(resourcesDirectory)/\(fileName)" }

    static func resolveChainFileSpecs(chain: Anime4KShaderChain) -> [Anime4KShaderFileSpec] {
        resolveAnime4KShaderFiles(chain: chain).map { Anime4KShaderFileSpec(name: $0) }
    }

    /// 文件缓存键为资源名；同一链重复加载不重复解析。
    static func cacheKey(for fileName: String) -> String { fileName }
}