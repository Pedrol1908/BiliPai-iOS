import Foundation

/// 上游 anime4k/gl/FboManager.kt 的 Swift 对照：Anime4K 多 Pass 离屏目标复用（尺寸/精度匹配且未被命名纹理保护），中间层使用半浮点精度。
enum FboPrecision: String, CaseIterable, Equatable {
    case rgba8 = "RGBA8"
    case r16f = "R16F"
    case rgba16f = "RGBA16F"

    var internalFormat: String { rawValue }
    var isHalfFloat: Bool { self == .r16f || self == .rgba16f }
}

struct FboTarget: Equatable {
    var id: Int
    var width: Int
    var height: Int
    var precision: FboPrecision
    var textureId: Int
}

final class FboManagerState {
    private var targets: [FboTarget] = []
    private var nextId = 1

    var count: Int { targets.count }

    func obtain(width: Int, height: Int, precision: FboPrecision, protectedTextureIds: Set<Int> = []) -> FboTarget {
        if let reused = targets.first(where: { $0.width == width && $0.height == height && $0.precision == precision && !protectedTextureIds.contains($0.textureId) }) {
            return reused
        }
        let id = nextId; nextId += 1
        let target = FboTarget(id: id, width: max(width, 1), height: max(height, 1), precision: precision, textureId: 1000 + id)
        targets.append(target)
        return target
    }

    func releaseAll() -> [Int] {
        let ids = targets.map { $0.id }
        targets.removeAll()
        return ids
    }

    func targetsSnapshot() -> [FboTarget] { targets }
}

/// CNN 特征必须保留负值，因此中间层默认使用 R16F/RGBA16F。
func resolveRequiredFboPrecision(isIntermediateFeature: Bool) -> FboPrecision {
    isIntermediateFeature ? .rgba16f : .rgba8
}