import Foundation

/// 上游 anime4k/Anime4KConfig.kt 的 Swift 对照：画质增强配置、FSR 锐化档位/目标尺寸、Anime4K 输入尺寸与散热降级。
/// 0 到 1 之间保留 9 个离散点，使锐化滑条每档变化 0.1。
let FSR_SHARPNESS_SLIDER_STEPS = 9
let FSR_MAX_SOURCE_TO_OUTPUT_SCALE: Float = 1.2
let DEFAULT_FSR_SHARPNESS: Float = 0.9

enum VideoEnhancementAlgorithm: String, Codable, Equatable {
    case anime4k = "ANIME4K"
    case fsr10 = "FSR_1_0"
}

enum Anime4KPreset: String, Codable, Equatable {
    case fast = "FAST"
    case quality = "QUALITY"
}

struct Anime4KRenderConfig: Codable, Equatable {
    var algorithm: VideoEnhancementAlgorithm = .anime4k
    var preset: Anime4KPreset = .fast
    var fsrSharpness: Float = DEFAULT_FSR_SHARPNESS
    var rememberAcrossVideos: Bool = false
    var rememberedEnabled: Bool = false

    enum CodingKeys: String, CodingKey { case algorithm, preset, fsrSharpness, rememberAcrossVideos, rememberedEnabled }

    init(algorithm: VideoEnhancementAlgorithm = .anime4k, preset: Anime4KPreset = .fast, fsrSharpness: Float = DEFAULT_FSR_SHARPNESS, rememberAcrossVideos: Bool = false, rememberedEnabled: Bool = false) {
        self.algorithm = algorithm
        self.preset = preset
        self.fsrSharpness = fsrSharpness
        self.rememberAcrossVideos = rememberAcrossVideos
        self.rememberedEnabled = rememberedEnabled
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        algorithm = try container.decodeIfPresent(VideoEnhancementAlgorithm.self, forKey: .algorithm) ?? .anime4k
        preset = try container.decodeIfPresent(Anime4KPreset.self, forKey: .preset) ?? .fast
        fsrSharpness = try container.decodeIfPresent(Float.self, forKey: .fsrSharpness) ?? DEFAULT_FSR_SHARPNESS
        rememberAcrossVideos = try container.decodeIfPresent(Bool.self, forKey: .rememberAcrossVideos) ?? false
        rememberedEnabled = try container.decodeIfPresent(Bool.self, forKey: .rememberedEnabled) ?? false
    }
}

/// 将历史连续滑条值归一化为当前 0.1 档位，避免出现 69% 一类残留显示。
func normalizeFsrSharpness(_ strength: Float) -> Float {
    if !strength.isFinite { return DEFAULT_FSR_SHARPNESS }
    let clamped = min(max(strength, 0), 1)
    return (clamped * 10).rounded() / 10
}

/// AMD RCAS 的 0 表示最强，数值每增加 1 表示锐度减半。
func resolveFsrRcasSharpnessStops(_ strength: Float) -> Float {
    2 * (1 - min(max(strength, 0), 1))
}

/// 低码率原生分辨率视频也允许执行 FSR：源宽高不超过显示区域 1.2 倍时做放大或 1:1 重建。
func shouldApplyFsr1Enhancement(sourceWidth: Int, sourceHeight: Int, outputWidth: Int, outputHeight: Int, maxSourceToOutputScale: Float = FSR_MAX_SOURCE_TO_OUTPUT_SCALE) -> Bool {
    if sourceWidth <= 0 || sourceHeight <= 0 || outputWidth <= 0 || outputHeight <= 0 || maxSourceToOutputScale <= 0 { return false }
    return Float(sourceWidth) <= Float(outputWidth) * maxSourceToOutputScale && Float(sourceHeight) <= Float(outputHeight) * maxSourceToOutputScale
}

/// FSR 1.0 官方建议最大 4 倍面积缩放（每条边最多 2 倍）。
func resolveFsr1TargetSize(sourceWidth: Int, sourceHeight: Int, requestedWidth: Int, requestedHeight: Int, glMaxTextureSize: Int) -> (width: Int, height: Int) {
    if sourceWidth <= 0 || sourceHeight <= 0 || requestedWidth <= 0 || requestedHeight <= 0 || glMaxTextureSize <= 0 { return (1, 1) }
    let requestedScale = min(Float(requestedWidth) / Float(sourceWidth), Float(requestedHeight) / Float(sourceHeight))
    let textureScale = min(Float(glMaxTextureSize) / Float(sourceWidth), Float(glMaxTextureSize) / Float(sourceHeight))
    let upper = min(max(requestedScale, 1), min(2, textureScale))
    let scale = max(upper, min(1, textureScale))
    let width = max(Int((Float(sourceWidth) * scale).rounded()), 1)
    let height = max(Int((Float(sourceHeight) * scale).rounded()), 1)
    return (width, height)
}

func resolveAnime4KPresetLabel(_ preset: Anime4KPreset) -> String {
    preset == .fast ? "效率档" : "质量档"
}

enum Anime4KShaderChain: String, Equatable {
    case kazumiEfficiency = "KAZUMI_EFFICIENCY"
    case kazumiQuality = "KAZUMI_QUALITY"
}

struct Anime4KRenderProfile: Equatable {
    let shaderChain: Anime4KShaderChain
}

func resolveAnime4KRenderProfile(preset: Anime4KPreset) -> Anime4KRenderProfile {
    Anime4KRenderProfile(shaderChain: preset == .fast ? .kazumiEfficiency : .kazumiQuality)
}

/// 只在输入超过 GPU 纹理上限时等比缩小，不按性能档主动压低 720P/1080P。
func resolveAnime4KInputSize(inputWidth: Int, inputHeight: Int, glMaxTextureSize: Int) -> (width: Int, height: Int) {
    if inputWidth <= 0 || inputHeight <= 0 || glMaxTextureSize <= 0 { return (1, 1) }
    let longEdge = max(inputWidth, inputHeight)
    if longEdge <= glMaxTextureSize { return (inputWidth, inputHeight) }
    let scale = Float(glMaxTextureSize) / Float(longEdge)
    return (max(Int((Float(inputWidth) * scale).rounded()), 1), max(Int((Float(inputHeight) * scale).rounded()), 1))
}

/// 按散热档位平滑收敛实际执行的增强管线，不改写用户持久化设置。
func resolveThermallyAdjustedEnhancement(config: Anime4KRenderConfig, thermalTier: DeviceThermalTier) -> Anime4KRenderConfig {
    switch thermalTier {
    case .normal:
        return config
    case .elevated:
        if config.algorithm == .anime4k && config.preset == .quality {
            var copy = config
            copy.preset = .fast
            return copy
        }
        return config
    case .critical:
        if config.algorithm == .anime4k {
            var copy = config
            copy.algorithm = .fsr10
            return copy
        }
        return config
    }
}

func encodeVideoEnhancementConfig(_ config: Anime4KRenderConfig) -> String {
    let encoder = JSONEncoder()
    guard let data = try? encoder.encode(config), let text = String(data: data, encoding: .utf8) else { return "{}" }
    return text
}

func decodeVideoEnhancementConfig(_ raw: String) -> Anime4KRenderConfig {
    if let object = try? JSONSerialization.jsonObject(with: Data(raw.utf8)) as? [String: Any],
       let storedPreset = object["preset"] as? String, storedPreset == "BALANCED" {
        // 旧中间档与 Kazumi 效率链相同，升级后继续归并到效率档。
        return Anime4KRenderConfig(preset: .fast)
    }
    guard let data = raw.data(using: .utf8), let decoded = try? JSONDecoder().decode(Anime4KRenderConfig.self, from: data) else {
        return Anime4KRenderConfig()
    }
    var config = decoded
    config.fsrSharpness = normalizeFsrSharpness(decoded.fsrSharpness)
    return config
}