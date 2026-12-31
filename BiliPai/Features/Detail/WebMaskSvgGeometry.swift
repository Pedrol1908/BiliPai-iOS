import Foundation

/// 上游 video/danmaku/WebMaskSvgGeometry.kt 的 Swift 对照：SVG 矩阵变换、viewBox 适配、形状轮廓解析与几何装配。
struct WebMaskTransform: Equatable {
    var a: Float = 1
    var b: Float = 0
    var c: Float = 0
    var d: Float = 1
    var x: Float = 0
    var y: Float = 0

    /// 矩阵按列向量左乘：lhs * rhs 表示先应用 rhs 再应用 lhs。
    static func * (lhs: WebMaskTransform, rhs: WebMaskTransform) -> WebMaskTransform {
        WebMaskTransform(
            a: lhs.a * rhs.a + lhs.c * rhs.b,
            b: lhs.b * rhs.a + lhs.d * rhs.b,
            c: lhs.a * rhs.c + lhs.c * rhs.d,
            d: lhs.b * rhs.c + lhs.d * rhs.d,
            x: lhs.a * rhs.x + lhs.c * rhs.y + lhs.x,
            y: lhs.b * rhs.x + lhs.d * rhs.y + lhs.y
        )
    }

    func applying(x px: Float, y py: Float) -> (x: Float, y: Float) {
        (a * px + c * py + x, b * px + d * py + y)
    }
}

enum WebMaskOutline: Equatable {
    case pathData(String)
    case rect(x: Float, y: Float, width: Float, height: Float)
    case ellipse(cx: Float, cy: Float, rx: Float, ry: Float)
    case polygon(points: [Float])
}

struct WebMaskSvgShape: Equatable {
    let outline: WebMaskOutline
    let transform: WebMaskTransform
    let evenOdd: Bool
}

struct WebMaskSvgGeometry: Equatable {
    let width: Int
    let height: Int
    let shapes: [WebMaskSvgShape]
}

private let webMaskNumberRegex = try! NSRegularExpression(pattern: "[-+]?(?:\\d+\\.?\\d*|\\.\\d+)(?:[eE][-+]?\\d+)?")

func webMaskSvgNumbers(_ raw: String) -> [Float] {
    let range = NSRange(raw.startIndex..<raw.endIndex, in: raw)
    return webMaskNumberRegex.matches(in: raw, options: [], range: range).compactMap { match in
        guard let swiftRange = Range(match.range, in: raw) else { return nil }
        return Float(raw[swiftRange])
    }
}

/// 解析 SVG transform 列表：matrix/translate/scale/rotate/skewX/skewY，按出现顺序复合。
func parseWebMaskTransform(_ raw: String?) -> WebMaskTransform {
    guard let raw = raw, !raw.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return WebMaskTransform() }
    let pattern = "([a-zA-Z]+)\\s*\\(([^)]*)\\)"
    guard let regex = try? NSRegularExpression(pattern: pattern) else { return WebMaskTransform() }
    let ns = raw as NSString
    var result = WebMaskTransform()
    let matches = regex.matches(in: raw, options: [], range: NSRange(location: 0, length: ns.length))
    for match in matches {
        guard match.numberOfRanges == 3 else { continue }
        let name = ns.substring(with: match.range(at: 1)).lowercased()
        let values = webMaskSvgNumbers(ns.substring(with: match.range(at: 2)))
        var step = WebMaskTransform()
        switch name {
        case "matrix":
            guard values.count >= 6 else { continue }
            step = WebMaskTransform(a: values[0], b: values[1], c: values[2], d: values[3], x: values[4], y: values[5])
        case "translate":
            guard !values.isEmpty else { continue }
            step = WebMaskTransform(x: values[0], y: values.count > 1 ? values[1] : 0)
        case "scale":
            guard !values.isEmpty else { continue }
            let sx = values[0]
            let sy = values.count > 1 ? values[1] : sx
            step = WebMaskTransform(a: sx, d: sy)
        case "rotate":
            guard !values.isEmpty else { continue }
            let radians = values[0] * Float.pi / 180
            let rotation = WebMaskTransform(a: cos(radians), b: sin(radians), c: -sin(radians), d: cos(radians))
            if values.count >= 3 {
                let cx = values[1], cy = values[2]
                step = WebMaskTransform(x: cx, y: cy) * rotation * WebMaskTransform(x: -cx, y: -cy)
            } else {
                step = rotation
            }
        case "skewx":
            guard !values.isEmpty else { continue }
            step = WebMaskTransform(c: tan(values[0] * Float.pi / 180))
        case "skewy":
            guard !values.isEmpty else { continue }
            step = WebMaskTransform(b: tan(values[0] * Float.pi / 180))
        default:
            continue
        }
        result = result * step
    }
    return result
}

/// viewBox 到视口的对齐适配：none 拉伸；meet 取较小缩放并居中/对齐；slice 取较大缩放。
func webMaskViewBoxTransform(viewBox: [Float], viewportWidth: Float, viewportHeight: Float, preserveAspectRatio: String?) -> WebMaskTransform {
    guard viewBox.count == 4, viewBox[2] > 0, viewBox[3] > 0 else { return WebMaskTransform() }
    let minX = viewBox[0], minY = viewBox[1], vbW = viewBox[2], vbH = viewBox[3]
    let scaleX = viewportWidth / vbW
    let scaleY = viewportHeight / vbH
    let raw = (preserveAspectRatio ?? "xMidYMid meet").trimmingCharacters(in: .whitespacesAndNewlines)
    if raw == "none" {
        return WebMaskTransform(a: scaleX, d: scaleY) * WebMaskTransform(x: -minX, y: -minY)
    }
    let slice = raw.contains("slice")
    let uniform = slice ? max(scaleX, scaleY) : min(scaleX, scaleY)
    let alignX: Float
    if raw.contains("xMin") { alignX = 0 } else if raw.contains("xMax") { alignX = 1 } else { alignX = 0.5 }
    let alignY: Float
    if raw.contains("YMin") { alignY = 0 } else if raw.contains("YMax") { alignY = 1 } else { alignY = 0.5 }
    let offsetX = (viewportWidth - vbW * uniform) * alignX
    let offsetY = (viewportHeight - vbH * uniform) * alignY
    return WebMaskTransform(x: offsetX, y: offsetY) * WebMaskTransform(a: uniform, d: uniform) * WebMaskTransform(x: -minX, y: -minY)
}

private func webMaskAttrFloat(_ attributes: [String: String], _ key: String, _ fallback: Float = 0) -> Float {
    guard let raw = attributes[key] else { return fallback }
    return webMaskSvgNumbers(raw).first ?? fallback
}

/// 解析单个 SVG 标签的几何轮廓；仅覆盖 path/rect/circle/ellipse/polygon。
func parseWebMaskOutline(tag: String, attributes: [String: String]) -> WebMaskOutline? {
    switch tag.lowercased() {
    case "path":
        guard let d = attributes["d"], !d.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
        return .pathData(d)
    case "rect":
        let width = webMaskAttrFloat(attributes, "width")
        let height = webMaskAttrFloat(attributes, "height")
        guard width > 0, height > 0 else { return nil }
        return .rect(x: webMaskAttrFloat(attributes, "x"), y: webMaskAttrFloat(attributes, "y"), width: width, height: height)
    case "circle":
        let r = webMaskAttrFloat(attributes, "r")
        guard r > 0 else { return nil }
        let cx = webMaskAttrFloat(attributes, "cx"), cy = webMaskAttrFloat(attributes, "cy")
        return .ellipse(cx: cx, cy: cy, rx: r, ry: r)
    case "ellipse":
        let rx = webMaskAttrFloat(attributes, "rx"), ry = webMaskAttrFloat(attributes, "ry")
        guard rx > 0, ry > 0 else { return nil }
        return .ellipse(cx: webMaskAttrFloat(attributes, "cx"), cy: webMaskAttrFloat(attributes, "cy"), rx: rx, ry: ry)
    case "polygon":
        let points = webMaskSvgNumbers(attributes["points"] ?? "")
        guard points.count >= 6, points.count % 2 == 0 else { return nil }
        return .polygon(points: points)
    default:
        return nil
    }
}

struct WebMaskSvgGeometryBuilder {
    var width: Int = 1920
    var height: Int = 1080
    private(set) var shapes: [WebMaskSvgShape] = []

    mutating func append(outline: WebMaskOutline, transform: WebMaskTransform, evenOdd: Bool) {
        shapes.append(WebMaskSvgShape(outline: outline, transform: transform, evenOdd: evenOdd))
    }

    func build() -> WebMaskSvgGeometry {
        WebMaskSvgGeometry(width: max(width, 1), height: max(height, 1), shapes: shapes)
    }
}