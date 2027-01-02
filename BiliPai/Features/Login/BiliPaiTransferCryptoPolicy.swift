import Foundation

/// 上游 login/BiliPaiTransferCrypto.kt 的 Swift 对照：扫码迁移加密信封（RSA-OAEP-SHA256 加密 AES 密钥、AES-GCM 载荷、GZIP 压缩、SHA256withRSA 签名与有效期校验）。
let BILI_TRANSFER_VERSION = 1
let BILI_TRANSFER_ENVELOPE_MAX_AGE_MS: Int64 = 5 * 60 * 1000

struct BiliPaiTransferEnvelopeSpec: Equatable {
    var version: Int = BILI_TRANSFER_VERSION
    var senderDeviceId: String
    var rsaTransformation: String = "RSA/ECB/OAEPWithSHA-256AndMGF1Padding"
    var aesTransformation: String = "AES/GCM/NoPadding"
    var signatureAlgorithm: String = "SHA256withRSA"
    var payloadIsGzipped: Bool = true
    var createdAtMillis: Int64
    var nonceBase64Length: Int
    var signaturePresent: Bool
}

func resolveBiliPaiTransferEnvelopeSpec(senderDeviceId: String, createdAtMillis: Int64, nonceLength: Int, hasSignature: Bool) -> BiliPaiTransferEnvelopeSpec {
    BiliPaiTransferEnvelopeSpec(senderDeviceId: senderDeviceId, createdAtMillis: createdAtMillis, nonceBase64Length: max(nonceLength, 0), signaturePresent: hasSignature)
}

func shouldAcceptBiliPaiTransferEnvelope(envelope: BiliPaiTransferEnvelopeSpec, receiverDeviceId: String, nowMillis: Int64) -> Bool {
    if envelope.version != BILI_TRANSFER_VERSION { return false }
    if envelope.senderDeviceId.isEmpty || envelope.senderDeviceId == receiverDeviceId { return false }
    if !envelope.signaturePresent || envelope.nonceBase64Length <= 0 { return false }
    let age = nowMillis - envelope.createdAtMillis
    return age >= 0 && age <= BILI_TRANSFER_ENVELOPE_MAX_AGE_MS
}

func resolveBiliPaiTransferRejectionReason(envelope: BiliPaiTransferEnvelopeSpec, receiverDeviceId: String, nowMillis: Int64) -> String? {
    if envelope.version != BILI_TRANSFER_VERSION { return "版本不受支持" }
    if envelope.senderDeviceId == receiverDeviceId { return "不能迁移到本机" }
    if !envelope.signaturePresent { return "缺少签名" }
    if envelope.nonceBase64Length <= 0 { return "缺少随机数" }
    let age = nowMillis - envelope.createdAtMillis
    if age > BILI_TRANSFER_ENVELOPE_MAX_AGE_MS { return "二维码已过期" }
    if age < 0 { return "时间戳异常" }
    return nil
}