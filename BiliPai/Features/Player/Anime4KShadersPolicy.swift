import Foundation

/// 上游 anime4k/gl/Anime4KShaders.kt 的 Swift 对照：GLES 3.0 输入转换/显示复制 shader 源码与 UV 翻转/纹理矩阵约定。
enum Anime4KShadersPolicy {
    static let glslVersion = "#version 300 es"
    static let externalTextureExtension = "GL_OES_EGL_image_external_essl3"

    static let vertexShaderSource = [
        "#version 300 es",
        "in vec2 aPosition;", "in vec2 aTexCoord;", "uniform mat4 uTexMatrix;", "uniform vec2 uFlip;", "uniform vec2 uPositionScale;", "out vec2 vTexCoord;",
        "void main() {", "    vec2 texCoord = aTexCoord;", "    if (uFlip.x > 0.5) texCoord.x = 1.0 - texCoord.x;", "    if (uFlip.y > 0.5) texCoord.y = 1.0 - texCoord.y;", "    vTexCoord = (uTexMatrix * vec4(texCoord, 0.0, 1.0)).xy;", "    gl_Position = vec4(aPosition * uPositionScale, 0.0, 1.0);", "}"
    ].joined(separator: "\n")

    static let externalCopyFragmentShaderSource = [
        "#version 300 es", "#extension GL_OES_EGL_image_external_essl3 : require", "precision highp float;", "uniform samplerExternalOES uTexture;", "in vec2 vTexCoord;", "out vec4 outColor;",
        "void main() {", "    outColor = texture(uTexture, vTexCoord);", "}"
    ].joined(separator: "\n")

    static let displayCopyFragmentShaderSource = [
        "#version 300 es", "precision highp float;", "uniform sampler2D uTexture;", "in vec2 vTexCoord;", "out vec4 outColor;",
        "void main() {", "    outColor = texture(uTexture, vTexCoord);", "}"
    ].joined(separator: "\n")
}

func resolveAnime4KVertexUvFlip(flipX: Bool, flipY: Bool) -> (x: Float, y: Float) {
    (flipX ? 1 : 0, flipY ? 1 : 0)
}