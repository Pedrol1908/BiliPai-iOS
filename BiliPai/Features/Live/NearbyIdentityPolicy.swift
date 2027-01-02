import Foundation
import CryptoKit

/// 上游 nearby/NearbyIdentity.kt 的 Swift 对照：设备独立 EC 身份参数、配对码指纹与证书信任校验（私钥不可导出、不使用宽松 TrustManager）。
enum NearbyIdentitySpec {
    static let alias = "bilipai_nearby_identity_v2"
    static let legacyAlias = "bilipai_nearby_identity_v1"
    static let ecCurve = "secp256r1"
    static let certificateSubject = "CN=BiliPai Nearby"
    static let validityYears = 20
    static let digests = ["NONE", "SHA256", "SHA384", "SHA512"]
    static let pinLength = 16
    static let trustAllEnabled = false
}

enum NearbyIdentityTrustError: Error, LocalizedError, Equatable {
    case invalidCertificateChain
    case expiredCertificate
    case notSelfSigned
    case pinMismatch

    var errorDescription: String? {
        switch self {
        case .invalidCertificateChain: return "设备证书不正确"
        case .expiredCertificate: return "设备证书已过期"
        case .notSelfSigned: return "设备证书签名无效"
        case .pinMismatch: return "设备身份不匹配，请重新配对"
        }
    }
}

/// 由设备公钥编码生成配对码（SHA-256 后取前 16 个字符的大写十六进制）。
func nearbyIdentityPin(publicKeyEncoded: Data) -> String {
    let digest = SHA256.hash(data: publicKeyEncoded)
    let hex = digest.map { String(format: "%02X", $0) }.joined()
    return String(hex.prefix(NearbyIdentitySpec.pinLength))
}

/// 严格证书校验：链中仅一张证书、在有效期内、自签名且配对码被用户接受。
func verifyNearbyPeerCertificate(chainCount: Int, isValid: Bool, isSelfSigned: Bool, pin: String, acceptPin: (String) -> Bool) -> Result<Void, NearbyIdentityTrustError> {
    if chainCount != 1 { return .failure(.invalidCertificateChain) }
    if !isValid { return .failure(.expiredCertificate) }
    if !isSelfSigned { return .failure(.notSelfSigned) }
    if !acceptPin(pin) { return .failure(.pinMismatch) }
    return .success(())
}

/// 旧别名仅在新身份初始化时清理，不迁移旧密钥。
func shouldDeleteLegacyNearbyAlias(legacyExists: Bool) -> Bool { legacyExists }

func shouldCreateNearbyIdentity(aliasExists: Bool) -> Bool { !aliasExists }