import Foundation
import Compression

enum BiliGrpcError: LocalizedError {
    case http(code: Int, grpcStatus: String?, message: String?)
    case transport(String)
    case decoding(String)

    var errorDescription: String? {
        switch self {
        case .http(let code, let grpcStatus, let message):
            let status = grpcStatus.map { "gRPC \($0)" } ?? "gRPC 未知状态"
            let detail = (message ?? "").removingPercentEncoding ?? (message ?? "")
            return "请求失败：HTTP \(code)，\(status)\(detail.isEmpty ? "" : "，\(detail)")"
        case .transport(let s): return "网络异常：\(s)"
        case .decoding(let s): return "数据解析失败：\(s)"
        }
    }
}

/// 直连 Bilibili App gRPC 网关（HTTP/2 + gRPC 帧），适配上游 BiliGrpcClient
final class BiliGrpcClient {
    private let vault: CredentialVault
    private let session: URLSession
    private let baseURL = "https://app.bilibili.com"
    private let traceID = "11111111111111111111111111111111:1111111111111111:0:0"

    init(vault: CredentialVault) {
        self.vault = vault
        let config = URLSessionConfiguration.ephemeral
        config.timeoutIntervalForRequest = 15
        config.timeoutIntervalForResource = 30
        config.requestCachePolicy = .reloadIgnoringLocalCacheData
        self.session = URLSession(configuration: config)
    }

    func request(
        path: String,
        message: Data,
        userAgent: String? = nil,
        build: Int = 2001100,
        version: String = "2.0.1",
        mobiApp: String = "android_hd",
        includeAccount: Bool = true
    ) async throws -> Data {
        guard let url = URL(string: baseURL + path) else { throw BiliGrpcError.transport("URL 无效") }
        let buvid = ensureBuvid()
        let ua = userAgent ?? "Mozilla/5.0 BiliDroid/2.0.1 (bbcallen@gmail.com) os/android model/android_hd mobi_app/android_hd build/2001100 channel/master innerVer/2001100 osVer/15 network/2"
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/grpc", forHTTPHeaderField: "content-type")
        req.setValue("identity", forHTTPHeaderField: "grpc-encoding")
        req.setValue("identity", forHTTPHeaderField: "grpc-accept-encoding")
        req.setValue(ua, forHTTPHeaderField: "user-agent")
        req.setValue("cronet", forHTTPHeaderField: "bili-http-engine")
        req.setValue(traceID, forHTTPHeaderField: "x-bili-trace-id")
        req.setValue(buvid, forHTTPHeaderField: "buvid")
        req.setValue(cookieHeader(buvid: buvid, includeAccount: includeAccount), forHTTPHeaderField: "cookie")
        req.setValue(metadataHeader(buvid: buvid, mobiApp: mobiApp, build: build, includeAccount: includeAccount), forHTTPHeaderField: "x-bili-metadata-bin")
        req.setValue(deviceHeader(buvid: buvid, mobiApp: mobiApp, build: build, version: version), forHTTPHeaderField: "x-bili-device-bin")
        req.setValue(fawkesHeader(mobiApp: mobiApp), forHTTPHeaderField: "x-bili-fawkes-req-bin")
        req.setValue(networkHeader(), forHTTPHeaderField: "x-bili-network-bin")
        req.setValue(localeHeader(), forHTTPHeaderField: "x-bili-locale-bin")
        if includeAccount, let token = vault.cookies["access_key"], !token.isEmpty {
            req.setValue("identify_v1 \(token)", forHTTPHeaderField: "authorization")
        }
        var frame = Data()
        frame.append(0)
        var length = UInt32(message.count).bigEndian
        withUnsafeBytes(of: &length) { frame.append(contentsOf: $0) }
        frame.append(message)
        req.httpBody = frame
        let (data, response) = try await session.data(for: req)
        guard let http = response as? HTTPURLResponse else { throw BiliGrpcError.transport("无 HTTP 响应") }
        let status = http.value(forHTTPHeaderField: "grpc-status")
        let grpcMessage = http.value(forHTTPHeaderField: "grpc-message")
        if !(200..<300).contains(http.statusCode) || (status != nil && status != "0") {
            throw BiliGrpcError.http(code: http.statusCode, grpcStatus: status, message: grpcMessage)
        }
        return try Self.unframe(data)
    }

    private func ensureBuvid() -> String {
        if let b = vault.cookies["buvid3"], !b.isEmpty { return b }
        let generated = UUID().uuidString.replacingOccurrences(of: "-", with: "").lowercased() + "infoc"
        vault.setCookie("buvid3", generated)
        return generated
    }

    private func cookieHeader(buvid: String, includeAccount: Bool) -> String {
        var parts = ["buvid3=\(buvid)"]
        if includeAccount {
            if let sess = vault.cookies["SESSDATA"], !sess.isEmpty { parts.append("SESSDATA=\(sess)") }
            if let csrf = vault.cookies["bili_jct"], !csrf.isEmpty { parts.append("bili_jct=\(csrf)") }
            if let mid = vault.cookies["DedeUserID"], !mid.isEmpty { parts.append("DedeUserID=\(mid)") }
        }
        return parts.joined(separator: "; ")
    }

    private func metadataHeader(buvid: String, mobiApp: String, build: Int, includeAccount: Bool) -> String {
        let data = ProtobufWriter.message { w in
            if includeAccount, let token = vault.cookies["access_key"], !token.isEmpty { w.string(1, token) }
            w.string(2, mobiApp)
            w.string(3, "android")
            w.int32(4, build)
            w.string(5, "master")
            w.string(6, buvid)
            w.string(7, "android")
        }
        return data.base64EncodedString()
    }

    private func deviceHeader(buvid: String, mobiApp: String, build: Int, version: String) -> String {
        let data = ProtobufWriter.message { w in
            w.int32(1, 5)
            w.int32(2, build)
            w.string(3, buvid)
            w.string(4, mobiApp)
            w.string(5, "android")
            w.string(6, "android")
            w.string(7, "master")
            w.string(8, "android")
            w.string(9, "android")
            w.string(10, "15")
            w.string(13, version)
        }
        return data.base64EncodedString()
    }

    private func fawkesHeader(mobiApp: String) -> String {
        let sessionID = String(UUID().uuidString.replacingOccurrences(of: "-", with: "").lowercased().prefix(8))
        let data = ProtobufWriter.message { w in
            w.string(1, mobiApp)
            w.string(2, "prod")
            w.string(3, sessionID)
        }
        return data.base64EncodedString()
    }

    private func networkHeader() -> String {
        let data = ProtobufWriter.message { w in w.int32(1, 1) }
        return data.base64EncodedString()
    }

    private func localeHeader() -> String {
        let ids = ProtobufWriter.message { w in
            w.string(1, "zh")
            w.string(2, "Hans")
            w.string(3, "CN")
        }
        let data = ProtobufWriter.message { w in
            w.bytes(1, ids)
            w.bytes(2, ids)
            w.string(3, "Asia/Shanghai")
        }
        return data.base64EncodedString()
    }

    static func unframe(_ data: Data) throws -> Data {
        guard data.count >= 5 else { throw BiliGrpcError.decoding("gRPC 响应为空") }
        let start = data.startIndex
        let flag = data[start]
        let length = data[(start + 1)..<(start + 5)].reduce(0) { ($0 << 8) | Int($1) }
        guard data.count >= 5 + length else { throw BiliGrpcError.decoding("gRPC 帧不完整") }
        let payload = data.subdata(in: (start + 5)..<(start + 5 + length))
        if flag == 1 { return try gunzip(payload) }
        return payload
    }

    static func gunzip(_ data: Data) throws -> Data {
        let bytes = [UInt8](data)
        guard bytes.count > 18, bytes[0] == 0x1f, bytes[1] == 0x8b else { return data }
        let flg = bytes[3]
        var pos = 10
        if flg & 0x04 != 0 {
            guard pos + 2 <= bytes.count else { throw BiliGrpcError.decoding("gzip 头损坏") }
            let xlen = Int(bytes[pos]) | (Int(bytes[pos + 1]) << 8)
            pos += 2 + xlen
        }
        if flg & 0x08 != 0 {
            while pos < bytes.count && bytes[pos] != 0 { pos += 1 }
            pos += 1
        }
        if flg & 0x10 != 0 {
            while pos < bytes.count && bytes[pos] != 0 { pos += 1 }
            pos += 1
        }
        if flg & 0x02 != 0 { pos += 2 }
        guard pos + 8 <= bytes.count else { throw BiliGrpcError.decoding("gzip 数据损坏") }
        let size = Int(UInt32(bytes[bytes.count - 4]) | (UInt32(bytes[bytes.count - 3]) << 8) | (UInt32(bytes[bytes.count - 2]) << 16) | (UInt32(bytes[bytes.count - 1]) << 24))
        if size == 0 { return Data() }
        let deflate = Array(bytes[pos..<(bytes.count - 8)])
        var out = [UInt8](repeating: 0, count: size)
        let decoded = deflate.withUnsafeBufferPointer { src in
            out.withUnsafeMutableBufferPointer { dst in
                compression_decode_buffer(dst.baseAddress!, dst.count, src.baseAddress!, src.count, nil, COMPRESSION_ZLIB)
            }
        }
        guard decoded > 0 else { throw BiliGrpcError.decoding("gzip 解压失败") }
        return Data(out.prefix(decoded))
    }
}