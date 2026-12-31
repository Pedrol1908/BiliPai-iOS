import Foundation

/// 上游 LiquidGlassShader.kt 的 Swift 对照：液态玻璃边缘折射 AGSL 着色器源码与键（iOS 侧供 Metal 移植参考/着色器字符串保留）。
let LIQUID_GLASS_SHADER_KEY = "bilipai_liquid_glass"

let LIQUID_GLASS_SHADER = """
uniform shader img;

uniform float2 resolution;
uniform float2 center;
uniform float2 size;
uniform float4 radius;
uniform float thickness;
uniform float refract_index;
uniform float refract_intensity;
uniform float4 foreground_color_premultiplied;

half sdfRect(half2 p, half4 r) {
  r.xy = (p.x > 0.0) ? r.xy : r.zw;
  r.x  = (p.y > 0.0) ? r.x  : r.y;
  half2 q = abs(p) - size + r.x;
  return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r.x;
}

half4 srcOver(half4 src, half4 dst) {
    half3 outRGB = (src.rgb + dst.rgb * (1.0 - src.a));
    float outA = src.a + (1.0 - src.a) * dst.a;
    return half4(outRGB, outA);
}

half interleavedGradientNoise(float2 coord) {
    float n = fract(52.9829189 * fract(dot(coord, float2(0.06711056, 0.00583715))));
    return half((n - 0.5) / 255.0);
}

half4 main(in float2 fragCoord) {
  half2 p = fragCoord - center;
  half sd = sdfRect(p, radius);
  half2 uv = fragCoord;

  if (sd < 0.0 && thickness > 0.0 && refract_intensity > 0.0) {
    half edge = clamp((thickness + sd) / thickness, 0.0, 1.0);
    half strength = edge * edge * refract_intensity;
    half2 direction = normalize(p / max(size, half2(1.0, 1.0)));
    uv += direction * strength * max(refract_index - 1.0, 0.0);
  }

  half4 result = srcOver(half4(foreground_color_premultiplied), img.eval(uv));
  half dither = interleavedGradientNoise(fragCoord);
  result.rgb = clamp(result.rgb + dither * result.a, half3(0.0), half3(result.a));
  return result;
}
"""