import Foundation
import Security
import CryptoKit

/// 上游 login/BiliPaiTransferKeyStore.kt 的 Swift 对照：二维码传输设备身份 RSA 2048 密钥对，私钥保存在安全存储中。
enum BiliPaiTransferKeyStore {
    static let alias = "bilipai.qr.transfer.identity"
    static let keySizeInBits = 2048

    enum KeyStoreError: Error, LocalizedError {
        case keychain(OSStatus)
        case publicKeyUnavailable

        var errorDescription: String? {
            switch self {
            case .keychain(let status): return "密钥存储访问失败（\(status)）"
            case .publicKeyUnavailable: return "无法读取传输公钥"
            }
        }
    }

    /// 读取或创建 RSA 2048 设备身份密钥对（用途：加密/解密/签名/验签，摘要 SHA-256/SHA-512）。
    static func getOrCreate() throws -> (publicKey: SecKey, privateKey: SecKey) {
        if let existing = try loadPrivateKey() {
            guard let publicKey = SecKeyCopyPublicKey(existing) else { throw KeyStoreError.publicKeyUnavailable }
            return (publicKey, existing)
        }
        let privateAttributes: [String: Any] = [
            kSecAttrIsPermanent as String: true,
            kSecAttrApplicationTag as String: Data(alias.utf8),
            kSecAttrCanEncrypt as String: true,
            kSecAttrCanDecrypt as String: true,
            kSecAttrCanSign as String: true,
            kSecAttrCanVerify as String: true
        ]
        let attributes: [String: Any] = [
            kSecAttrKeyType as String: kSecAttrKeyTypeRSA,
            kSecAttrKeySizeInBits as String: keySizeInBits,
            kSecPrivateKeyAttrs as String: privateAttributes
        ]
        var error: Unmanaged<CFError>?
        guard let privateKey = SecKeyCreateRandomKey(attributes as CFDictionary, &error) else {
            throw error?.takeRetainedValue() ?? KeyStoreError.publicKeyUnavailable
        }
        guard let publicKey = SecKeyCopyPublicKey(privateKey) else { throw KeyStoreError.publicKeyUnavailable }
        return (publicKey, privateKey)
    }

    private static func loadPrivateKey() throws -> SecKey? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassKey,
            kSecAttrApplicationTag as String: Data(alias.utf8),
            kSecAttrKeyClass as String: kSecAttrKeyClassPrivate,
            kSecReturnRef as String: true
        ]
        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        if status == errSecItemNotFound { return nil }
        guard status == errSecSuccess else { throw KeyStoreError.keychain(status) }
        guard let item = item, CFGetTypeID(item) == SecKeyGetTypeID() else { throw KeyStoreError.publicKeyUnavailable }
        return unsafeBitCast(item, to: SecKey.self)
    }

    private static func derLength(_ length: Int) -> Data {
        if length < 0x80 { return Data([UInt8(length)]) }
        var value = length
        var bytes: [UInt8] = []
        while value > 0 {
            bytes.insert(UInt8(value & 0xFF), at: 0)
            value >>= 8
        }
        return Data([0x80 | UInt8(bytes.count)] + bytes)
    }

    private static func derTLV(_ tag: UInt8, _ content: Data) -> Data {
        var output = Data([tag])
        output.append(derLength(content.count))
        output.append(content)
        return output
    }

    /// 导出 X.509 SubjectPublicKeyInfo DER（PKCS#1 公钥外包 AlgorithmIdentifier 与 BIT STRING）。
    static func publicKeyX509DER(_ publicKey: SecKey) throws -> Data {
        var error: Unmanaged<CFError>?
        guard let pkcs1 = SecKeyCopyExternalRepresentation(publicKey, &error) as Data? else {
            throw error?.takeRetainedValue() ?? KeyStoreError.publicKeyUnavailable
        }
        let algorithm = Data([0x30, 0x0D, 0x06, 0x09, 0x2A, 0x86, 0x48, 0x86, 0xF7, 0x0D, 0x01, 0x01, 0x01, 0x05, 0x00])
        let bitString = derTLV(0x03, Data([0x00]) + pkcs1)
        return derTLV(0x30, algorithm + bitString)
    }

    /// 与 BiliPaiTransferCodec 的 receiverDeviceId 指纹一致：SHA-256(X.509 DER) 的 base64url 无换行编码。
    static func publicKeyFingerprint(_ publicKey: SecKey) throws -> String {
        let der = try publicKeyX509DER(publicKey)
        let digest = Data(SHA256.hash(data: der))
        return digest.base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
    }
}