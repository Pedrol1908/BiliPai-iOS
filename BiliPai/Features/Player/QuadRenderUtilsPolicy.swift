import Foundation

/// 上游 anime4k/gl/QuadRenderUtils.kt 的 Swift 对照：复用全屏四边形顶点/纹理坐标（TRIANGLE_STRIP，位置 2 float + UV 2 float，stride 16 字节）。
let QUAD_VERTICES: [Float] = [
    -1, -1, 0, 0,
    1, -1, 1, 0,
    -1, 1, 0, 1,
    1, 1, 1, 1
]

struct QuadVertexLayout: Equatable {
    var positionSize: Int = 2
    var texCoordSize: Int = 2
    var strideBytes: Int = 16
    var vertexCount: Int = 4
    var primitive: String = "TRIANGLE_STRIP"
    var positionHandleName: String = "aPosition"
    var texCoordHandleName: String = "aTexCoord"
}

func resolveQuadVertexLayout() -> QuadVertexLayout { QuadVertexLayout() }

func resolveQuadPositionOffset(vertexIndex: Int) -> Int { vertexIndex * 4 }
func resolveQuadTexCoordOffset(vertexIndex: Int) -> Int { vertexIndex * 4 + 2 }

func shouldDrawQuad(positionHandle: Int, texCoordHandle: Int) -> Bool {
    positionHandle >= 0 && texCoordHandle >= 0 && QUAD_VERTICES.count == 16
}