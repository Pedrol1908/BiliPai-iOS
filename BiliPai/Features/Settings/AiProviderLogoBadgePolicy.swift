import Foundation

/// 上游 settings/AiProviderLogoBadge.kt 的 Swift 对照：AI 厂商官方 Logo 徽章规格（圆角 0.28*size、品牌底色、暗色描边透明度）。
enum AiModelVendor: String, CaseIterable, Equatable {
    case deepseek = "DEEPSEEK", openai = "OPENAI", anthropic = "ANTHROPIC", google = "GOOGLE", openrouter = "OPENROUTER", qwen = "QWEN", zhipu = "ZHIPU", moonshot = "MOONSHOT", xai = "XAI", siliconflow = "SILICONFLOW", meta = "META", mistral = "MISTRAL", ollama = "OLLAMA", custom = "CUSTOM"
}

struct AiProviderLogoSpec: Equatable {
    var vendor: AiModelVendor
    var logoName: String?
    var brandColorHex: UInt32
    var sizeDp: Float = 20
    var cornerRadiusDp: Float
    var borderAlpha: Float
    var usesNetworkImage: Bool = false
}

func resolveAiProviderLogoName(_ vendor: AiModelVendor) -> String? {
    switch vendor {
    case .deepseek: return "ic_ai_vendor_deepseek"
    case .openai: return "ic_ai_vendor_openai"
    case .anthropic: return "ic_ai_vendor_claude"
    case .google: return "ic_ai_vendor_gemini"
    case .openrouter: return "ic_ai_vendor_openrouter"
    case .qwen: return "ic_ai_vendor_qwen"
    case .zhipu: return "ic_ai_vendor_zhipu"
    case .moonshot: return "ic_ai_vendor_moonshot"
    case .xai: return "ic_ai_vendor_grok"
    case .siliconflow: return "ic_ai_vendor_siliconflow"
    case .meta: return "ic_ai_vendor_meta"
    case .mistral: return "ic_ai_vendor_mistral"
    case .ollama: return "ic_ai_vendor_ollama"
    case .custom: return nil
    }
}

func resolveAiProviderBrandColorHex(_ vendor: AiModelVendor) -> UInt32 {
    switch vendor {
    case .deepseek: return 0x4D6BFE
    case .openai: return 0x10A37F
    case .anthropic: return 0xD97757
    case .google: return 0x4285F4
    case .openrouter: return 0x6366F1
    case .qwen: return 0x615CED
    case .zhipu: return 0x3859FF
    case .moonshot: return 0x1F1F1F
    case .xai: return 0x000000
    case .siliconflow: return 0x6D5DFC
    case .meta: return 0x0866FF
    case .mistral: return 0xFF7005
    case .ollama: return 0x111111
    case .custom: return 0x808080
    }
}

func resolveAiProviderLogoSpec(vendor: AiModelVendor, sizeDp: Float = 20) -> AiProviderLogoSpec {
    let borderAlpha: Float = (vendor == .xai || vendor == .moonshot || vendor == .ollama) ? 0.22 : 0.12
    return AiProviderLogoSpec(vendor: vendor, logoName: resolveAiProviderLogoName(vendor), brandColorHex: resolveAiProviderBrandColorHex(vendor), sizeDp: max(sizeDp, 0), cornerRadiusDp: max(sizeDp, 0) * 0.28, borderAlpha: borderAlpha)
}