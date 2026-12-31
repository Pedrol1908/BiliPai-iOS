import Foundation

/// 上游 download/DownloadSplitArchive.kt 的 Swift 对照：把分离的视频/音频轨写入不压缩 ZIP（video.mp4、audio.m4a），每块检查取消。
enum DownloadSplitArchiveError: Error, Equatable {
    case sourceUnreadable(URL)
    case outputUnwritable(URL)
    case entryTooLarge(URL)
}

private let downloadZipLocalSignature: UInt32 = 0x04034b50
private let downloadZipCentralSignature: UInt32 = 0x02014b50
private let downloadZipEndSignature: UInt32 = 0x06054b50
private let downloadZipChunkSize = 64 * 1024

private let downloadCRC32Table: [UInt32] = {
    var table = [UInt32](repeating: 0, count: 256)
    for index in 0..<256 {
        var value = UInt32(index)
        for _ in 0..<8 {
            value = (value & 1) != 0 ? (0xEDB88320 ^ (value >> 1)) : (value >> 1)
        }
        table[index] = value
    }
    return table
}()

private func downloadCRC32Update(_ crc: UInt32, _ data: Data) -> UInt32 {
    var value = crc
    for byte in data {
        value = downloadCRC32Table[Int((value ^ UInt32(byte)) & 0xFF)] ^ (value >> 8)
    }
    return value
}

private extension Data {
    mutating func appendLE16(_ value: UInt16) {
        var little = value.littleEndian
        Swift.withUnsafeBytes(of: &little) { append(contentsOf: $0) }
    }

    mutating func appendLE32(_ value: UInt32) {
        var little = value.littleEndian
        Swift.withUnsafeBytes(of: &little) { append(contentsOf: $0) }
    }
}

private func computeSplitArchiveCRCAndSize(of url: URL, checkActive: () throws -> Void) throws -> (crc: UInt32, size: UInt32) {
    guard let handle = try? FileHandle(forReadingFrom: url) else { throw DownloadSplitArchiveError.sourceUnreadable(url) }
    defer { try? handle.close() }
    var crc: UInt32 = 0xFFFFFFFF
    var total: UInt64 = 0
    while true {
        try checkActive()
        let chunk = try handle.read(upToCount: downloadZipChunkSize) ?? Data()
        if chunk.isEmpty { break }
        total += UInt64(chunk.count)
        if total > UInt64(UInt32.max) { throw DownloadSplitArchiveError.entryTooLarge(url) }
        crc = downloadCRC32Update(crc, chunk)
    }
    return (crc ^ 0xFFFFFFFF, UInt32(total))
}

private func makeSplitArchiveLocalHeader(name: String, crc: UInt32, size: UInt32) -> Data {
    var data = Data()
    data.appendLE32(downloadZipLocalSignature)
    data.appendLE16(20)
    data.appendLE16(0)
    data.appendLE16(0)
    data.appendLE16(0)
    data.appendLE16(0x21)
    data.appendLE32(crc)
    data.appendLE32(size)
    data.appendLE32(size)
    let nameBytes = Data(name.utf8)
    data.appendLE16(UInt16(nameBytes.count))
    data.appendLE16(0)
    data.append(nameBytes)
    return data
}

private func makeSplitArchiveCentralHeader(name: String, crc: UInt32, size: UInt32, localOffset: UInt32) -> Data {
    var data = Data()
    data.appendLE32(downloadZipCentralSignature)
    data.appendLE16(20)
    data.appendLE16(20)
    data.appendLE16(0)
    data.appendLE16(0)
    data.appendLE16(0)
    data.appendLE16(0x21)
    data.appendLE32(crc)
    data.appendLE32(size)
    data.appendLE32(size)
    let nameBytes = Data(name.utf8)
    data.appendLE16(UInt16(nameBytes.count))
    data.appendLE16(0)
    data.appendLE16(0)
    data.appendLE16(0)
    data.appendLE16(0)
    data.appendLE32(0)
    data.appendLE32(localOffset)
    data.append(nameBytes)
    return data
}

private func makeSplitArchiveEndRecord(entryCount: UInt16, directorySize: UInt32, directoryOffset: UInt32) -> Data {
    var data = Data()
    data.appendLE32(downloadZipEndSignature)
    data.appendLE16(0)
    data.appendLE16(0)
    data.appendLE16(entryCount)
    data.appendLE16(entryCount)
    data.appendLE32(directorySize)
    data.appendLE32(directoryOffset)
    data.appendLE16(0)
    return data
}

func writeSplitDownloadArchive(videoURL: URL, audioURL: URL, outputURL: URL, checkActive: () throws -> Void) throws {
    let sources: [(String, URL)] = [("video.mp4", videoURL), ("audio.m4a", audioURL)]
    let fileManager = FileManager.default
    for (_, url) in sources {
        guard fileManager.isReadableFile(atPath: url.path) else { throw DownloadSplitArchiveError.sourceUnreadable(url) }
    }
    let directory = outputURL.deletingLastPathComponent()
    if !fileManager.fileExists(atPath: directory.path) {
        try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
    }
    if fileManager.fileExists(atPath: outputURL.path) { try fileManager.removeItem(at: outputURL) }
    guard fileManager.createFile(atPath: outputURL.path, contents: nil) else { throw DownloadSplitArchiveError.outputUnwritable(outputURL) }
    let output = try FileHandle(forWritingTo: outputURL)
    var centralDirectory = Data()
    var offset: UInt64 = 0
    var entryCount: UInt16 = 0
    do {
        for (name, url) in sources {
            try checkActive()
            let (crc, size) = try computeSplitArchiveCRCAndSize(of: url, checkActive: checkActive)
            guard offset <= UInt64(UInt32.max) else { throw DownloadSplitArchiveError.entryTooLarge(url) }
            let localOffset = UInt32(offset)
            let localHeader = makeSplitArchiveLocalHeader(name: name, crc: crc, size: size)
            try output.write(contentsOf: localHeader)
            offset += UInt64(localHeader.count)
            guard let input = try? FileHandle(forReadingFrom: url) else { throw DownloadSplitArchiveError.sourceUnreadable(url) }
            defer { try? input.close() }
            while true {
                try checkActive()
                let chunk = try input.read(upToCount: downloadZipChunkSize) ?? Data()
                if chunk.isEmpty { break }
                try output.write(contentsOf: chunk)
                offset += UInt64(chunk.count)
            }
            centralDirectory.append(makeSplitArchiveCentralHeader(name: name, crc: crc, size: size, localOffset: localOffset))
            entryCount += 1
        }
        try checkActive()
        guard offset <= UInt64(UInt32.max), centralDirectory.count <= Int(UInt32.max) else { throw DownloadSplitArchiveError.entryTooLarge(outputURL) }
        let directoryOffset = UInt32(offset)
        try output.write(contentsOf: centralDirectory)
        offset += UInt64(centralDirectory.count)
        let endRecord = makeSplitArchiveEndRecord(entryCount: entryCount, directorySize: UInt32(centralDirectory.count), directoryOffset: directoryOffset)
        try output.write(contentsOf: endRecord)
        try output.close()
    } catch {
        try? output.close()
        try? fileManager.removeItem(at: outputURL)
        throw error
    }
}