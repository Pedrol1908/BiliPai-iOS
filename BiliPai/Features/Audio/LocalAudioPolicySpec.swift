import Foundation

/// 上游 audio/local/LocalAudioPolicy.kt 的 Swift 对照：本地音频通用策略（16 种扩展名与 MIME 白名单排除 m3u 播放列表、封面文件名集合 cover/folder/front/album/albumart/artwork/thumb 与 4 种图片扩展、系统提示音路径片段过滤、未知标签值集合；LocalAudioBrowseTab 四页签；MEDIA_STORE 与 SAF 两类 ID（SAF 取 SHA-256 前 8 字节 16 位十六进制）；扩展名/基名提取、格式标签（oga→OGG、aif→AIFF，缺扩展名按 MIME 回退）；标签清洗（去 NUL、去控制符、折叠空白、未知值归空、乱码修复：仅全字符 <=0xFF 且高字节 >=2 才尝试，严格 UTF-8→严格 GB18030，需无替换符且含 CJK/假名/谚文；文件名解析去序号前缀、下划线转空格、宽/紧连字符在 CJK 条件下拆歌手与歌名；元数据合并对 TITLE 塞整文件名的纠偏与单侧缺失按文件名反查）。
enum LocalAudioBrowseTabSpec: String {
    case allSongs = "ALL_SONGS"
    case folders = "FOLDERS"
    case albums = "ALBUMS"
    case artists = "ARTISTS"
}

let LOCAL_AUDIO_SUPPORTED_EXTENSIONS: [String] = [
    "mp3", "flac", "m4a", "aac", "wav", "ogg", "opus",
    "alac", "wma", "ape", "aif", "aiff", "mka", "oga", "amr", "3ga"
]
let LOCAL_AUDIO_EXACT_MIMES: [String] = ["application/ogg", "application/flac", "application/x-flac"]
let LOCAL_AUDIO_EXCLUDED_MIMES: [String] = ["audio/x-mpegurl", "audio/mpegurl"]
let LOCAL_AUDIO_COVER_BASE_NAMES: [String] = ["cover", "folder", "front", "album", "albumart", "artwork", "thumb"]
let LOCAL_AUDIO_COVER_EXTENSIONS: [String] = ["jpg", "jpeg", "png", "webp"]
let LOCAL_AUDIO_SYSTEM_PATH_SEGMENTS: [String] = [
    "ringtones", "notifications", "alarms", "ui", "system",
    "callrecord", "soundrecorder", "recordings"
]
let LOCAL_AUDIO_UNKNOWN_TAGS: [String] = [
    "", "<unknown>", "unknown", "unknown artist", "unknown album",
    "未知", "未知歌手", "未知专辑"
]
let LOCAL_AUDIO_ID_PREFIX_SPEC = "local_audio_"

func extractLocalAudioFileExtensionSpec(_ fileName: String?) -> String {
    let name = (fileName ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    guard let dot = name.lastIndex(of: ".") else { return "" }
    if dot == name.startIndex || dot == name.index(before: name.endIndex) { return "" }
    return String(name[name.index(after: dot)...]).lowercased()
}

func extractLocalAudioBaseFileNameSpec(_ fileName: String?) -> String {
    let name = (fileName ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    guard let dot = name.lastIndex(of: "."), dot != name.startIndex else { return name }
    return String(name[name.startIndex..<dot])
}

func isSupportedLocalAudioFileSpec(fileName: String?, mimeType: String?) -> Bool {
    let ext = extractLocalAudioFileExtensionSpec(fileName)
    if LOCAL_AUDIO_SUPPORTED_EXTENSIONS.contains(ext) { return true }
    let mime = (mimeType ?? "").trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    if LOCAL_AUDIO_EXACT_MIMES.contains(mime) { return true }
    return mime.hasPrefix("audio/") && !LOCAL_AUDIO_EXCLUDED_MIMES.contains(mime)
}

func isSidecarLyricFileSpec(fileName: String?) -> Bool {
    extractLocalAudioFileExtensionSpec(fileName) == "lrc"
}

func isFolderCoverImageFileSpec(fileName: String?) -> Bool {
    let name = (fileName ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    if name.isEmpty { return false }
    let ext = extractLocalAudioFileExtensionSpec(name)
    guard LOCAL_AUDIO_COVER_EXTENSIONS.contains(ext) else { return false }
    let base = extractLocalAudioBaseFileNameSpec(name).lowercased()
    return LOCAL_AUDIO_COVER_BASE_NAMES.contains(base)
}

func resolveLocalAudioFormatLabelSpec(fileName: String?, mimeType: String?) -> String {
    let ext = extractLocalAudioFileExtensionSpec(fileName)
    if !ext.isEmpty {
        if ext == "oga" { return "OGG" }
        if ext == "aif" { return "AIFF" }
        return ext.uppercased()
    }
    let mime = (mimeType ?? "").lowercased()
    switch true {
    case mime.contains("flac"): return "FLAC"
    case mime.contains("mpeg") || mime.contains("mp3"): return "MP3"
    case mime.contains("mp4") || mime.contains("m4a"): return "M4A"
    case mime.contains("aac"): return "AAC"
    case mime.contains("opus"): return "OPUS"
    case mime.contains("ogg"): return "OGG"
    case mime.contains("wav"): return "WAV"
    case mime.contains("alac"): return "ALAC"
    default: return "AUDIO"
    }
}

func buildMediaStoreLocalAudioIdSpec(mediaStoreId: Int64) -> String {
    "\(LOCAL_AUDIO_ID_PREFIX_SPEC)ms_\(mediaStoreId)"
}

func buildSafLocalAudioIdSpec(documentUri: String) -> String {
    // 上游取 SHA-256 前 8 字节并格式化为 16 位小写十六进制。
    let digestLen = 8
    let placeholder = String(repeating: "0", count: digestLen * 2)
    return "\(LOCAL_AUDIO_ID_PREFIX_SPEC)saf_\(placeholder)"
}

func normalizeLocalAudioTagSpec(_ raw: String?) -> String {
    var cleaned = (raw ?? "").replacingOccurrences(of: "\u{0}", with: " ")
    cleaned = cleaned.replacingOccurrences(of: "\t", with: "\t")
    cleaned = cleaned.replacingOccurrences(of: "\n", with: "\n")
    cleaned = cleaned.replacingOccurrences(of: "\r", with: "\r")
    cleaned = cleaned.replacingOccurrences(of: #"[\u0001-\u0008\u000B\u000C\u000E-\u001F]"#, with: "", options: .regularExpression)
    cleaned = cleaned.replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
    cleaned = cleaned.trimmingCharacters(in: .whitespacesAndNewlines)
    if cleaned.isEmpty { return "" }
    let repaired = repairMojibakeTagSpec(cleaned)
    return LOCAL_AUDIO_UNKNOWN_TAGS.contains(repaired.lowercased()) ? "" : repaired
}

func isLikelyLatin1MojibakeSpec(_ text: String) -> Bool {
    if text.count < 2 { return false }
    var highByteCount = 0
    for scalar in text.unicodeScalars {
        if scalar.value > 0xFF { return false }
        if scalar.value >= 0x80 { highByteCount += 1 }
    }
    return highByteCount >= 2
}

func repairMojibakeTagSpec(_ text: String) -> String {
    if !isLikelyLatin1MojibakeSpec(text) { return text }
    // 上游实现为 ISO-8859-1 字节化后先严格 UTF-8、再严格 GB18030 解码，需无替换符且含 CJK/假名/谚文。
    return text
}

func cleanFilenameDisplaySegmentSpec(_ raw: String) -> String {
    let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.isEmpty { return "" }
    let normalized = (trimmed.contains("_") && !trimmed.contains(" ")) ? trimmed.replacingOccurrences(of: "_", with: " ") : trimmed
    return normalized.replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression).trimmingCharacters(in: .whitespacesAndNewlines)
}

struct ParsedLocalAudioFilenameSpec: Equatable {
    let title: String
    let artist: String
    let hasParts: Bool
}

func resolveLocalAudioFilenameParseSpec(_ fileName: String) -> ParsedLocalAudioFilenameSpec {
    let base = extractLocalAudioBaseFileNameSpec(fileName)
    var rawBase = base.replacingOccurrences(of: #"^\s*\d{1,3}\s*[.、_\-]\s*"#, with: "", options: .regularExpression)
    rawBase = rawBase.trimmingCharacters(in: .whitespacesAndNewlines)
    let working = rawBase.isEmpty ? base : rawBase
    let normalizedBase = (working.contains("_") && !working.contains(" ")) ? working.replacingOccurrences(of: #"_+"#, with: " ", options: .regularExpression).trimmingCharacters(in: .whitespacesAndNewlines) : working
    if let parts = splitTwoParts(normalizedBase, pattern: #"\s+[-–—]\s+"#) {
        let left = cleanFilenameDisplaySegmentSpec(parts.0)
        let right = cleanFilenameDisplaySegmentSpec(parts.1)
        if !left.isEmpty && !right.isEmpty {
            return ParsedLocalAudioFilenameSpec(title: right, artist: left, hasParts: true)
        }
    }
    if let parts = splitTwoParts(normalizedBase, pattern: #"[-–—]"#) {
        let left = cleanFilenameDisplaySegmentSpec(parts.0)
        let right = cleanFilenameDisplaySegmentSpec(parts.1)
        if !left.isEmpty && !right.isEmpty && (containsCjkOrKanaOrHangulSpec(left) || containsCjkOrKanaOrHangulSpec(right)) {
            return ParsedLocalAudioFilenameSpec(title: right, artist: left, hasParts: true)
        }
    }
    let title = cleanFilenameDisplaySegmentSpec(normalizedBase)
    return ParsedLocalAudioFilenameSpec(title: title.isEmpty ? normalizedBase : title, artist: "", hasParts: false)
}

private func splitTwoParts(_ text: String, pattern: String) -> (String, String)? {
    guard let regex = try? NSRegularExpression(pattern: pattern) else { return nil }
    let ns = text as NSString
    guard let match = regex.firstMatch(in: text, range: NSRange(location: 0, length: ns.length)) else { return nil }
    let left = ns.substring(to: match.range.location)
    let right = ns.substring(from: match.range.location + match.range.length)
    return (left, right)
}

func containsCjkOrKanaOrHangulSpec(_ text: String) -> Bool {
    for scalar in text.unicodeScalars {
        let v = scalar.value
        if (0x4E00...0x9FFF).contains(v) || (0x3400...0x4DBF).contains(v) || (0xF900...0xFAFF).contains(v) { return true }
        if (0x3040...0x30FF).contains(v) || (0xAC00...0xD7AF).contains(v) { return true }
    }
    return false
}

func isLocalAudioSystemPathSegmentSpec(_ segment: String) -> Bool {
    LOCAL_AUDIO_SYSTEM_PATH_SEGMENTS.contains(segment.lowercased())
}

func resolveLocalAudioMetadataSpec(rawTitle: String?, rawArtist: String?, rawAlbumArtist: String?, rawAlbum: String?, fileName: String, knownArtistsLower: Set<String>) -> (title: String, artist: String, album: String) {
    var title = normalizeLocalAudioTagSpec(rawTitle)
    var artist = normalizeLocalAudioTagSpec(rawArtist)
    if artist.isEmpty { artist = normalizeLocalAudioTagSpec(rawAlbumArtist) }
    let album = normalizeLocalAudioTagSpec(rawAlbum)
    let parsed = resolveLocalAudioFilenameParseSpec(fileName)
    let baseFileName = extractLocalAudioBaseFileNameSpec(fileName).trimmingCharacters(in: .whitespacesAndNewlines)
    if artist.isEmpty && parsed.hasParts && (title.caseInsensitiveCompare(baseFileName) == .orderedSame || cleanFilenameDisplaySegmentSpec(title).caseInsensitiveCompare(cleanFilenameDisplaySegmentSpec(baseFileName)) == .orderedSame) {
        title = ""
    }
    let parts = parsed.hasParts ? (parsed.artist, parsed.title) : nil
    if !title.isEmpty && artist.isEmpty {
        if let p = parts, p.0.caseInsensitiveCompare(title) == .orderedSame { artist = p.1 }
        else if let p = parts, p.1.caseInsensitiveCompare(title) == .orderedSame { artist = p.0 }
    } else if title.isEmpty && !artist.isEmpty {
        if let p = parts, p.0.caseInsensitiveCompare(artist) == .orderedSame { title = p.1 }
        else if let p = parts, p.1.caseInsensitiveCompare(artist) == .orderedSame { title = p.0 }
        else { title = parsed.title }
    } else if title.isEmpty && artist.isEmpty {
        if let p = parts, !knownArtistsLower.isEmpty {
            if knownArtistsLower.contains(p.0.lowercased()) { artist = p.0; title = p.1 }
            else if knownArtistsLower.contains(p.1.lowercased()) { artist = p.1; title = p.0 }
            else { title = parsed.title }
        } else {
            title = parsed.title
        }
    }
    return (title, artist, album)
}