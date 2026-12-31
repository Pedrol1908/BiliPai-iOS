import Foundation

/// 上游 CommonListAlignedRows.kt 的 Swift 对照：合集资源独占整行、普通视频按列数分组的列表行布局。
struct CommonListAlignedRow: Equatable {
    let indices: ClosedRange<Int>
    let fullWidth: Bool
    let key: String
}

func resolveCommonListAlignedRows(isCollectionResource: [Bool], renderKeys: [String], columns: Int) -> [CommonListAlignedRow] {
    let count = max(columns, 1)
    let total = isCollectionResource.count
    var rows: [CommonListAlignedRow] = []
    var start = 0
    func keyAt(_ index: Int) -> String { index < renderKeys.count ? renderKeys[index] : String(index) }
    while start < total {
        if isCollectionResource[start] {
            rows.append(CommonListAlignedRow(indices: start...start, fullWidth: true, key: keyAt(start)))
            start += 1
        } else {
            var end = start + 1
            while end < total && end - start < count && !isCollectionResource[end] { end += 1 }
            rows.append(CommonListAlignedRow(indices: start...(end - 1), fullWidth: false, key: "common_video_row_" + keyAt(start)))
            start = end
        }
    }
    return rows
}