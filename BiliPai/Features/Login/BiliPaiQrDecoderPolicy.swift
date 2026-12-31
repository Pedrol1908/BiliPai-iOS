import Foundation

/// 上游 login/BiliPaiQrDecoder.kt 的 Swift 对照：YUV 亮度帧 0/90/180/270 旋转、相册 2 的幂采样与登录/接力二维码载荷校验。
struct QrLuminanceFrame: Equatable {
    let bytes: [UInt8]
    let width: Int
    let height: Int
}

func rotateQrLuminance(bytes: [UInt8], width: Int, height: Int, rotation: Int) -> QrLuminanceFrame? {
    if width <= 0 || height <= 0 || Int64(width) * Int64(height) > Int64(bytes.count) { return nil }
    if ![0, 90, 180, 270].contains(rotation) { return nil }
    if rotation == 0 { return QrLuminanceFrame(bytes: bytes, width: width, height: height) }
    let rotatedWidth = rotation == 180 ? width : height
    let rotatedHeight = rotation == 180 ? height : width
    var output = [UInt8](repeating: 0, count: width * height)
    for y in 0..<height {
        for x in 0..<width {
            let index: Int
            switch rotation {
            case 90: index = x * rotatedWidth + (height - 1 - y)
            case 180: index = (height - 1 - y) * width + (width - 1 - x)
            default: index = (width - 1 - x) * rotatedWidth + y
            }
            output[index] = bytes[y * width + x]
        }
    }
    return QrLuminanceFrame(bytes: output, width: rotatedWidth, height: rotatedHeight)
}

func resolveQrAlbumSampleSize(width: Int, height: Int, maxDimension: Int) -> Int? {
    if width <= 0 || height <= 0 || maxDimension <= 0 { return nil }
    let longest = Int64(max(width, height))
    var sample = 1
    while (longest + Int64(sample) - 1) / Int64(sample) > Int64(maxDimension) {
        if sample > Int.max / 2 { return nil }
        sample *= 2
    }
    return sample
}

func isSupportedBiliPaiQrPayload(_ raw: String) -> Bool {
    raw.hasPrefix("bilipai://transfer/") || raw.hasPrefix("bilipai://ext/") || BilibiliLoginQrParser.parseBilibiliLoginQr(raw) != nil
}

func extractTvAuthCode(_ raw: String) -> String? {
    guard let parsed = BilibiliLoginQrParser.parseBilibiliLoginQr(raw), parsed.type == .tv else { return nil }
    return parsed.key
}