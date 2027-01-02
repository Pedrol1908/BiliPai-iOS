import Foundation

/// 上游 AiSummaryNoteDraftPolicy.kt 的 Swift 对照：AI 总结大纲转笔记块、草稿横幅与追加到已有笔记。
struct AiSummaryOutlinePart: Equatable {
    var timestamp: Int64 = 0
    var content: String = ""
}

struct AiSummaryOutline: Equatable {
    var timestamp: Int64 = 0
    var title: String = ""
    var partOutline: [AiSummaryOutlinePart] = []
}

struct AiSummaryModelResult: Equatable {
    var summary: String = ""
    var outline: [AiSummaryOutline] = []
}

struct AiSummaryInput: Equatable {
    var modelResult: AiSummaryModelResult? = nil
}

enum AiSummaryNoteDraftPolicy {
    static func buildAiSummaryNoteBlocks(aiSummary: AiSummaryInput, cid: Int64, pageIndex: Int, cidCount: Int) -> [VideoNoteEditorBlock] {
        let modelResult = aiSummary.modelResult
        var blocks: [VideoNoteEditorBlock] = [VideoNoteEditorBlock.makeText("AI 总结\n", bold: true)]
        let summary = (modelResult?.summary ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        if !summary.isEmpty { blocks.append(VideoNoteEditorBlock.makeText(summary + "\n\n")) }
        for outline in modelResult?.outline ?? [] {
            blocks.append(VideoNoteEditorBlock.makeTimestamp(seconds: outline.timestamp, cid: cid, index: pageIndex, cidCount: cidCount))
            blocks.append(VideoNoteEditorBlock.makeText(" " + outline.title + "\n", bold: true))
            for part in outline.partOutline {
                blocks.append(VideoNoteEditorBlock.makeTimestamp(seconds: part.timestamp, cid: cid, index: pageIndex, cidCount: cidCount))
                blocks.append(VideoNoteEditorBlock.makeText(" " + part.content + "\n", unorderedList: true))
            }
            blocks.append(VideoNoteEditorBlock.makeText("\n"))
        }
        if blocks.count == 1 {
            blocks.append(VideoNoteEditorBlock.makeText("这条视频暂时没有可写入的 AI 总结内容。\n"))
        }
        return blocks
    }

    static func resolveAiSummaryDraftBannerText() -> String {
        "\n\n来自 AI 总结的草稿，尚未保存：\n"
    }

    static func buildVideoNoteDraftFromAiSummary(title: String, aiSummary: AiSummaryInput, cid: Int64, pageIndex: Int, cidCount: Int, existingDocument: VideoNoteEditorDocument? = nil) -> VideoNoteEditorDocument {
        let generatedBlocks = buildAiSummaryNoteBlocks(aiSummary: aiSummary, cid: cid, pageIndex: pageIndex, cidCount: cidCount)
        let existing = existingDocument
        let existingTitle = existing?.title.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let resolvedTitle = !existingTitle.isEmpty ? existing!.title : (!trimmedTitle.isEmpty ? title : "视频笔记")
        if var existing = existing, hasVideoNoteBodyContent(existing) {
            existing.title = resolvedTitle
            existing.blocks = existing.blocks + [VideoNoteEditorBlock.makeText(resolveAiSummaryDraftBannerText(), bold: true, highlight: true)] + generatedBlocks
            return existing
        }
        return VideoNoteEditorDocument(title: resolvedTitle, blocks: generatedBlocks)
    }
}