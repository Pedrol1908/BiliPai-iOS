import Foundation
import CryptoKit

/// 上游 anime4k/gl/GlProgramBinaryCache.kt 的 Swift 对照：GL 程序二进制缓存键（驱动签名 vendor|renderer|version|fingerprint，SHA-256 覆盖驱动与顶点/片元源码，序列化为 4 字节大端格式头 + 二进制）。
struct GlProgramBinaryCacheSpec: Equatable {
    var driverSignature: String
    var cacheKeyHex: String
    var format: Int
    var serializedPrefixHex: String
    var maxCacheFileBytes: Int = 8 * 1024 * 1024
}

func buildGlDriverSignature(vendor: String, renderer: String, version: String, buildFingerprint: String) -> String {
    "\(vendor)|\(renderer)|\(version)|\(buildFingerprint)"
}

func buildGlProgramBinaryCacheKeyHex(driverSignature: String, vertexSource: String, fragmentSource: String) -> String {
    var data = Data()
    data.append(driverSignature.data(using: .utf8) ?? Data())
    data.append(0)
    data.append(vertexSource.data(using: .utf8) ?? Data())
    data.append(0)
    data.append(fragmentSource.data(using: .utf8) ?? Data())
    let digest = SHA256.hash(data: data)
    return digest.map { String(format: "%02x", $0) }.joined()
}

func serializeGlProgramBinary(format: Int, binary: Data) -> Data {
    var out = Data()
    out.append(UInt8((format >> 24) & 0xFF))
    out.append(UInt8((format >> 16) & 0xFF))
    out.append(UInt8((format >> 8) & 0xFF))
    out.append(UInt8(format & 0xFF))
    out.append(binary)
    return out
}

func shouldRejectGlProgramBinaryCacheFile(sizeBytes: Int, maxBytes: Int = 8 * 1024 * 1024) -> Bool {
    sizeBytes < 5 || sizeBytes > max(maxBytes, 0)
}