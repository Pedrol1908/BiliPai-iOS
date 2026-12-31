import Foundation
import CryptoKit

/// 上游 login/QrTransferModels.kt 的 Swift 对照：设备间传输请求/信封模型、载荷版本与二维码编解码校验。
struct BiliPaiTransferRequest: Codable, Equatable {
    var version: Int = 1
    let transferId: String
    let receiverDeviceId: String
    let receiverPublicKey: String
    let expiresAt: Int64

    init(version: Int = 1, transferId: String, receiverDeviceId: String, receiverPublicKey: String, expiresAt: Int64) {
        self.version = version
        self.transferId = transferId
        self.receiverDeviceId = receiverDeviceId
        self.receiverPublicKey = receiverPublicKey
        self.expiresAt = expiresAt
    }

    enum CodingKeys: String, CodingKey { case version, transferId, receiverDeviceId, receiverPublicKey, expiresAt }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        version = try container.decodeIfPresent(Int.self, forKey: .version) ?? 1
        transferId = try container.decode(String.self, forKey: .transferId)
        receiverDeviceId = try container.decode(String.self, forKey: .receiverDeviceId)
        receiverPublicKey = try container.decode(String.self, forKey: .receiverPublicKey)
        expiresAt = try container.decode(Int64.self, forKey: .expiresAt)
    }
}

struct BiliPaiTransferEnvelope: Codable, Equatable {
    var version: Int = 1
    let transferId: String
    let senderDeviceId: String
    let senderPublicKey: String
    let wrappedKey: String
    let iv: String
    let ciphertext: String
    let signature: String
    let expiresAt: Int64

    init(version: Int = 1, transferId: String, senderDeviceId: String, senderPublicKey: String, wrappedKey: String, iv: String, ciphertext: String, signature: String, expiresAt: Int64) {
        self.version = version
        self.transferId = transferId
        self.senderDeviceId = senderDeviceId
        self.senderPublicKey = senderPublicKey
        self.wrappedKey = wrappedKey
        self.iv = iv
        self.ciphertext = ciphertext
        self.signature = signature
        self.expiresAt = expiresAt
    }

    enum CodingKeys: String, CodingKey { case version, transferId, senderDeviceId, senderPublicKey, wrappedKey, iv, ciphertext, signature, expiresAt }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        version = try container.decodeIfPresent(Int.self, forKey: .version) ?? 1
        transferId = try container.decode(String.self, forKey: .transferId)
        senderDeviceId = try container.decode(String.self, forKey: .senderDeviceId)
        senderPublicKey = try container.decode(String.self, forKey: .senderPublicKey)
        wrappedKey = try container.decode(String.self, forKey: .wrappedKey)
        iv = try container.decode(String.self, forKey: .iv)
        ciphertext = try container.decode(String.self, forKey: .ciphertext)
        signature = try container.decode(String.self, forKey: .signature)
        expiresAt = try container.decode(Int64.self, forKey: .expiresAt)
    }
}

/// 加密载荷版本；接收端遇到不匹配会显式拒绝。
let BILIPAI_TRANSFER_PAYLOAD_VERSION = 2

enum BiliPaiTransferJSON: Codable, Equatable {
    case string(String)
    case int(Int64)
    case double(Double)
    case bool(Bool)
    case array([BiliPaiTransferJSON])
    case object([String: BiliPaiTransferJSON])
    case null

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if container.decodeNil() { self = .null; return }
        if let value = try? container.decode(Bool.self) { self = .bool(value); return }
        if let value = try? container.decode(Int64.self) { self = .int(value); return }
        if let value = try? container.decode(Double.self) { self = .double(value); return }
        if let value = try? container.decode(String.self) { self = .string(value); return }
        if let value = try? container.decode([BiliPaiTransferJSON].self) { self = .array(value); return }
        if let value = try? container.decode([String: BiliPaiTransferJSON].self) { self = .object(value); return }
        throw DecodingError.dataCorruptedError(in: container, debugDescription: "Unsupported JSON value")
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .string(let value): try container.encode(value)
        case .int(let value): try container.encode(value)
        case .double(let value): try container.encode(value)
        case .bool(let value): try container.encode(value)
        case .array(let value): try container.encode(value)
        case .object(let value): try container.encode(value)
        case .null: try container.encodeNil()
        }
    }
}

struct BiliPaiTransferredFile: Codable, Equatable {
    let name: String
    let content: String
}

struct BiliPaiTransferredJsPlugin: Codable, Equatable {
    let manifest: BiliPaiTransferJSON
    let script: String
    var grantedCapabilities: Set<String> = []
    var enabled: Bool = false

    enum CodingKeys: String, CodingKey { case manifest, script, grantedCapabilities, enabled }

    init(manifest: BiliPaiTransferJSON, script: String, grantedCapabilities: Set<String> = [], enabled: Bool = false) {
        self.manifest = manifest
        self.script = script
        self.grantedCapabilities = grantedCapabilities
        self.enabled = enabled
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        manifest = try container.decode(BiliPaiTransferJSON.self, forKey: .manifest)
        script = try container.decode(String.self, forKey: .script)
        grantedCapabilities = try container.decodeIfPresent(Set<String>.self, forKey: .grantedCapabilities) ?? []
        enabled = try container.decodeIfPresent(Bool.self, forKey: .enabled) ?? false
    }
}

struct BiliPaiTransferredBpxExtension: Codable, Equatable {
    let id: String
    let name: String
    let source: String
    var settingValues: [String: String] = [:]
    var enabled: Bool = false

    enum CodingKeys: String, CodingKey { case id, name, source, settingValues, enabled }

    init(id: String, name: String, source: String, settingValues: [String: String] = [:], enabled: Bool = false) {
        self.id = id
        self.name = name
        self.source = source
        self.settingValues = settingValues
        self.enabled = enabled
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        source = try container.decode(String.self, forKey: .source)
        settingValues = try container.decodeIfPresent([String: String].self, forKey: .settingValues) ?? [:]
        enabled = try container.decodeIfPresent(Bool.self, forKey: .enabled) ?? false
    }
}

/// 可直接安装的原始包（皮肤或外部 Kotlin 插件）。
struct BiliPaiTransferredPackage: Codable, Equatable {
    let name: String
    let bytesBase64: String
}

/// JSON 规则插件：shared_prefs XML 与各插件的 JSON 文件。
struct BiliPaiTransferredJsonRules: Codable, Equatable {
    var sharedPrefsXml: String? = nil
    var files: [BiliPaiTransferredFile] = []

    enum CodingKeys: String, CodingKey { case sharedPrefsXml, files }

    init(sharedPrefsXml: String? = nil, files: [BiliPaiTransferredFile] = []) {
        self.sharedPrefsXml = sharedPrefsXml
        self.files = files
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        sharedPrefsXml = try container.decodeIfPresent(String.self, forKey: .sharedPrefsXml)
        files = try container.decodeIfPresent([BiliPaiTransferredFile].self, forKey: .files) ?? []
    }
}

struct BiliPaiTransferPayload: Codable, Equatable {
    var version: Int = BILIPAI_TRANSFER_PAYLOAD_VERSION
    let session: BiliPaiTransferJSON
    var contentOnly: Bool = false
    var settingsJson: String? = nil
    var jsonRules: BiliPaiTransferredJsonRules? = nil
    var jsPlugins: [BiliPaiTransferredJsPlugin] = []
    var bpxExtensions: [BiliPaiTransferredBpxExtension] = []
    var skins: [BiliPaiTransferredPackage] = []
    var kotlinPlugins: [BiliPaiTransferredPackage] = []
    var keepsakes: [BiliPaiTransferJSON] = []

    enum CodingKeys: String, CodingKey {
        case version, session, contentOnly, settingsJson, jsonRules, jsPlugins, bpxExtensions, skins, kotlinPlugins, keepsakes
    }

    init(version: Int = BILIPAI_TRANSFER_PAYLOAD_VERSION, session: BiliPaiTransferJSON, contentOnly: Bool = false, settingsJson: String? = nil, jsonRules: BiliPaiTransferredJsonRules? = nil, jsPlugins: [BiliPaiTransferredJsPlugin] = [], bpxExtensions: [BiliPaiTransferredBpxExtension] = [], skins: [BiliPaiTransferredPackage] = [], kotlinPlugins: [BiliPaiTransferredPackage] = [], keepsakes: [BiliPaiTransferJSON] = []) {
        self.version = version
        self.session = session
        self.contentOnly = contentOnly
        self.settingsJson = settingsJson
        self.jsonRules = jsonRules
        self.jsPlugins = jsPlugins
        self.bpxExtensions = bpxExtensions
        self.skins = skins
        self.kotlinPlugins = kotlinPlugins
        self.keepsakes = keepsakes
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        version = try container.decodeIfPresent(Int.self, forKey: .version) ?? BILIPAI_TRANSFER_PAYLOAD_VERSION
        session = try container.decode(BiliPaiTransferJSON.self, forKey: .session)
        contentOnly = try container.decodeIfPresent(Bool.self, forKey: .contentOnly) ?? false
        settingsJson = try container.decodeIfPresent(String.self, forKey: .settingsJson)
        jsonRules = try container.decodeIfPresent(BiliPaiTransferredJsonRules.self, forKey: .jsonRules)
        jsPlugins = try container.decodeIfPresent([BiliPaiTransferredJsPlugin].self, forKey: .jsPlugins) ?? []
        bpxExtensions = try container.decodeIfPresent([BiliPaiTransferredBpxExtension].self, forKey: .bpxExtensions) ?? []
        skins = try container.decodeIfPresent([BiliPaiTransferredPackage].self, forKey: .skins) ?? []
        kotlinPlugins = try container.decodeIfPresent([BiliPaiTransferredPackage].self, forKey: .kotlinPlugins) ?? []
        keepsakes = try container.decodeIfPresent([BiliPaiTransferJSON].self, forKey: .keepsakes) ?? []
    }

    func isContentEmpty() -> Bool {
        settingsJson == nil && jsonRules == nil && jsPlugins.isEmpty && bpxExtensions.isEmpty && skins.isEmpty && kotlinPlugins.isEmpty && keepsakes.isEmpty
    }
}

enum BiliPaiTransferCodecError: Error, LocalizedError, Equatable {
    case qrTooLarge
    case notRequestQr
    case badVersion
    case expired
    case receiverMismatch
    case tooLargeToReduce
    case notEnvelopeQr
    case invalidPayload

    var errorDescription: String? {
        switch self {
        case .qrTooLarge: return "二维码内容过大"
        case .notRequestQr: return "不是 BiliPai 传输二维码"
        case .badVersion: return "传输请求版本无效"
        case .expired: return "传输请求已过期"
        case .receiverMismatch: return "接收设备标识校验失败"
        case .tooLargeToReduce: return "传输内容过大"
        case .notEnvelopeQr: return "不是 BiliPai 加密传输二维码"
        case .invalidPayload: return "传输内容无法解析"
        }
    }
}

enum BiliPaiTransferCodec {
    static let maxQrChars = 100_000
    /// 单二维码信封上限；更大的信封交给 BiliPaiTransferChunks 分块。
    static let singleQrMaxChars = 1_100
    /// 128 x 1,500 base64 分块字符最多解码为 144,000 字节信封。
    static let chunkedEnvelopeMaxChars = 144_000

    private static let requestPrefix = "bilipai://transfer/request?payload="
    private static let envelopePrefix = "bilipai://transfer/envelope?payload="

    static func encodeRequest(_ request: BiliPaiTransferRequest) -> String {
        requestPrefix + encode(jsonString(request))
    }

    static func decodeRequest(_ raw: String, now: Int64 = Int64(Date().timeIntervalSince1970 * 1000)) throws -> BiliPaiTransferRequest {
        if raw.utf16.count > maxQrChars { throw BiliPaiTransferCodecError.qrTooLarge }
        guard raw.hasPrefix(requestPrefix) else { throw BiliPaiTransferCodecError.notRequestQr }
        let payload = String(raw.dropFirst(requestPrefix.count))
        guard let decoded = decode(payload), let request = try? JSONDecoder().decode(BiliPaiTransferRequest.self, from: decoded) else { throw BiliPaiTransferCodecError.invalidPayload }
        if request.version != 1 || request.transferId.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { throw BiliPaiTransferCodecError.badVersion }
        if request.expiresAt <= now { throw BiliPaiTransferCodecError.expired }
        guard let keyData = base64URLDecode(request.receiverPublicKey) else { throw BiliPaiTransferCodecError.receiverMismatch }
        let fingerprint = base64URLEncode(Data(SHA256.hash(data: keyData)))
        if fingerprint != request.receiverDeviceId { throw BiliPaiTransferCodecError.receiverMismatch }
        return request
    }

    static func encodeEnvelope(_ envelope: BiliPaiTransferEnvelope) -> String {
        envelopePrefix + encode(jsonString(envelope))
    }

    /// 在 UI 尝试绘制前由编解码层决定二维码容量；超过单码上限时走分块。
    static func encodeEnvelopeQrs(_ envelope: BiliPaiTransferEnvelope) -> [String] {
        let encoded = encodeEnvelope(envelope)
        if encoded.utf16.count <= singleQrMaxChars { return [encoded] }
        return (try? BiliPaiTransferChunks.split(transferId: envelope.transferId, envelope: encoded)) ?? [encoded]
    }

    static func decodeEnvelope(_ raw: String) throws -> BiliPaiTransferEnvelope {
        if raw.utf16.count > chunkedEnvelopeMaxChars { throw BiliPaiTransferCodecError.tooLargeToReduce }
        guard raw.hasPrefix(envelopePrefix) else { throw BiliPaiTransferCodecError.notEnvelopeQr }
        let payload = String(raw.dropFirst(envelopePrefix.count))
        guard let decoded = decode(payload), let envelope = try? JSONDecoder().decode(BiliPaiTransferEnvelope.self, from: decoded) else { throw BiliPaiTransferCodecError.invalidPayload }
        return envelope
    }

    private static func jsonString<T: Encodable>(_ value: T) -> String {
        let encoder = JSONEncoder()
        guard let data = try? encoder.encode(value), let text = String(data: data, encoding: .utf8) else { return "{}" }
        return text
    }

    private static func base64URLEncode(_ data: Data) -> String {
        data.base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
    }

    private static func base64URLDecode(_ value: String) -> Data? {
        var text = value.replacingOccurrences(of: "-", with: "+").replacingOccurrences(of: "_", with: "/")
        let remainder = text.count % 4
        if remainder > 0 { text += String(repeating: "=", count: 4 - remainder) }
        return Data(base64Encoded: text)
    }

    private static func encode(_ value: String) -> String {
        base64URLEncode(Data(value.utf8))
    }

    private static func decode(_ value: String) -> Data? {
        base64URLDecode(value)
    }
}