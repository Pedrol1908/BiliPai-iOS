import Foundation

/// 上游 nearby/NearbyTlsKeyManager.kt 的 Swift 对照：普通 Socket 与 SSLEngine 连接选择同一设备身份别名（算法名或 算法_ 前缀）。
struct NearbyTlsKeyManagerPolicy: Equatable {
    let identityAlias: String
    let identityAlgorithm: String

    func supports(keyType: String?) -> Bool {
        guard let keyType else { return false }
        return keyType == identityAlgorithm || keyType.hasPrefix("\(identityAlgorithm)_")
    }

    func clientAliases(keyType: String?) -> [String]? {
        supports(keyType: keyType) ? [identityAlias] : nil
    }

    func serverAliases(keyType: String?) -> [String]? {
        clientAliases(keyType: keyType)
    }

    func chooseClientAlias(keyTypes: [String]) -> String? {
        keyTypes.contains { supports(keyType: $0) } ? identityAlias : nil
    }

    func chooseServerAlias(keyType: String?) -> String? {
        supports(keyType: keyType) ? identityAlias : nil
    }

    func chooseEngineClientAlias(keyTypes: [String]) -> String? {
        chooseClientAlias(keyTypes: keyTypes)
    }

    func chooseEngineServerAlias(keyType: String?) -> String? {
        chooseServerAlias(keyType: keyType)
    }

    func isIdentityAlias(_ alias: String?) -> Bool {
        alias == identityAlias
    }
}