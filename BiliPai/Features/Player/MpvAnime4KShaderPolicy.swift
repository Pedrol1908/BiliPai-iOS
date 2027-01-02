import Foundation

/// 上游 anime4k/gl/MpvAnime4KShader.kt 的 Swift 对照：Anime4K mpv shader_hook 多 Pass GLSL 解析（//!DESC 分段、//!HOOK/BIND/SAVE/WIDTH/HEIGHT/WHEN/COMPONENTS 指令与纹理尺寸）。
struct MpvAnime4KTextureSize: Equatable { var width: Int; var height: Int }

struct MpvAnime4KShaderPass: Equatable {
    var sourceName: String
    var index: Int
    var description: String
    var hook: String
    var bindings: [String]
    var save: String?
    var widthExpression: String?
    var heightExpression: String?
    var whenExpression: String?
    var components: Int
    var shaderBody: String
}

func parseMpvAnime4KShaderPasses(sourceName: String, source: String) -> [MpvAnime4KShaderPass] {
    var result: [MpvAnime4KShaderPass] = []
    var description = ""
    var hook = ""
    var bindings: [String] = []
    var save: String? = nil
    var widthExpr: String? = nil
    var heightExpr: String? = nil
    var whenExpr: String? = nil
    var components = 4
    var body: [String] = []
    var active = false

    func flush() {
        guard active else { return }
        result.append(MpvAnime4KShaderPass(sourceName: sourceName, index: result.count, description: description, hook: hook, bindings: bindings, save: save, widthExpression: widthExpr, heightExpression: heightExpr, whenExpression: whenExpr, components: components, shaderBody: body.joined(separator: "\n")))
    }

    for rawLine in source.components(separatedBy: .newlines) {
        let line = rawLine
        if line.hasPrefix("//!DESC ") {
            flush()
            active = true
            description = String(line.dropFirst("//!DESC ".count)).trimmingCharacters(in: .whitespaces)
            hook = ""; bindings = []; save = nil; widthExpr = nil; heightExpr = nil; whenExpr = nil; components = 4; body = []
            continue
        }
        guard active else { continue }
        if line.hasPrefix("//!") {
            let directive = String(line.dropFirst(3)).trimmingCharacters(in: .whitespaces)
            let parts = directive.split(separator: " ", maxSplits: 1).map(String.init)
            let name = parts.first ?? ""
            let value = parts.count > 1 ? parts[1] : ""
            switch name {
            case "HOOK": hook = value
            case "BIND": bindings.append(value)
            case "SAVE": save = value.isEmpty ? nil : value
            case "WIDTH": widthExpr = value.isEmpty ? nil : value
            case "HEIGHT": heightExpr = value.isEmpty ? nil : value
            case "WHEN": whenExpr = value.isEmpty ? nil : value
            case "COMPONENTS": components = Int(value) ?? 4
            default: break
            }
        } else {
            body.append(line)
        }
    }
    flush()
    return result
}

func resolveMpvAnime4KPassTextureSize(width: Int, height: Int) -> MpvAnime4KTextureSize {
    MpvAnime4KTextureSize(width: max(width, 1), height: max(height, 1))
}