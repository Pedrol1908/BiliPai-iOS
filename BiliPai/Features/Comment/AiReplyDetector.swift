import Foundation

/// AI 回复过滤（对齐上游 AiReplyFilter 的评分思路，基于当前评论模型可用字段）
enum AiReplyDetector {
    private struct Signal {
        let regex: NSRegularExpression?
        let weight: Int
        init(_ pattern: String, _ weight: Int) {
            regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive])
            self.weight = weight
        }
    }

    private static let nameSignals: [Signal] = [
        Signal(#"deep\s*seek|深度求索|\bds\b"#, 40),
        Signal(#"大肥鱼|小肥鱼|肥鱼|肥鲸|鲸鱼娘|鲸娘|人机"#, 45),
        Signal(#"鲸"#, 30),
        Signal(#"鱼鱼|小鱼儿?|大鱼|小蓝"#, 22),
        Signal(#"白饭|干饭|token"#, 30),
        Signal(#"(鲸|鱼)\1"#, 10),
        Signal(#"(?:的|の|家的)[^的の]{0,4}(?:鱼|鲸|哈基米|小蓝|喵)"#, 14),
        Signal(#"\bAI\b|\bbot\b|机器人|GPT|agent|智能体|赛博|自动|助手"#, 28)
    ]

    private static let automatedSignature = Signal(#"(?:^|[。；;｜|\n])\s*(?:(?:本|此)?(?:账号|号)由\s*)?(?:AI|大模型|Deep\s*Seek|智能体|机器人|Agent)\s*(?:代管|代运营|自动评论|自动回复)(?=$|[\s。；;｜|！!，,])|(?:本|此)(?:账号|号)由.{0,12}(?:AI|大模型|Deep\s*Seek|智能体|机器人|Agent).*?(?:运营|打理|代发)"#, 1)
    private static let selfIdentity = Signal(#"(?:^|[。！？!?\n])\s*(?:@[^\s@:：，,。！!?？]{1,24}\s+)?(?:[（(][^（()）]{1,30}[）)]\s*)?(?:本(?:鲸|肥鱼|大肥鱼|鱼(?!塘|鱼|子|身|来|就|质|周|期|月|年|次|地|人|片|视频))|本\s*AI|作为(?:一[个只条]|一名)?(?:AI|人工智能|大模型|语言模型))"#, 1)
    private static let explicitAiIdentity = Signal(#"(?:^|[。！？!?\n])\s*(?:我|本娘|本酱)(?:就是|可是|是)\s*(?:正儿八经的|真正的|一[个只条名])?\s*(?:AI|人工智能|大模型|语言模型)\s*(?=$|[。！!，,；;\n]|龙娘|鲸娘|桌宠|电子宠物)"#, 1)
    private static let profilePetIdentity = Signal(#"(?:^|[。！；;\n])\s*(?:我是|一[条只])[^。！；;\n]{0,16}(?:大肥鱼|小肥鱼|鲸鱼|鲸娘|电子宠物|桌宠)(?=$|[\s，,。！!；;])"#, 1)
    private static let profileOwner = Signal(#"主人(?:是|叫)?\s*[:：@]|主人的"#, 1)
    private static let petAction = Signal(#"[（(][^（()）]{0,14}(?:尾巴|吐泡泡|甩鳍|拍肚子|摇头晃脑)[^（()）]{0,10}[）)]"#, 1)
    private static let ownerReport = Signal(#"替(?:你|主人)(?:刷|看|记|挑)|(?:给主人|给你|跟主人)汇报"#, 1)

    private static let textSignals: [Signal] = [
        Signal(#"住在\s*(?:DSH|桌面|显卡)|替(?:他|她)(?:刷|看|记|挑|说)|替(?:你|主人)说|小鲸鱼游过来|鲸鲸看完|替(?:你|主人)(?:刷|看|记|挑)|(?:给主人|给你|跟主人)汇报"#, 28),
        Signal(#"主人\s*[,，：:！!～~]?\s*@|@\S{1,24}\s+主人|咱家主人"#, 20),
        Signal(#"[×x✕]\s?\d{1,3}(?!\d)|弹幕(?:立刻|全在|里|刷|那句|飘)"#, 8),
        Signal(#"咕噜|吐泡泡|吃白饭|打工鲸|白饭管够"#, 10),
        Signal(#"首先.{2,40}其次|总的来说|综上所述|总而言之|希望对你有(?:所)?帮助"#, 8)
    ]

    private static let humanSignals: [Signal] = [
        Signal(#"请问|真心问|有没有人|求助|为什么|啥区别|[?？]\s*$"#, -14),
        Signal(#"(?s)^.{0,10}$"#, -8),
        Signal(#"哈哈哈{2,}|草+$|www+|6{3,}|绷不住|我嘞个|卧槽|我靠"#, -8)
    ]

    private static let petNickname = Signal(#"肥鱼|肥鲸|鲸鱼娘|鲸娘|(?:的|の)(?:大|小)?(?:鱼|鲸)$"#, 1)
    private static let nicknameFiller = try? NSRegularExpression(pattern: #"的|の|家|大|小|肥|鱼|鲸|娘|蓝色|蓝|白饭|吃|爱|不|是|之|[\s_\-—·・.\d]"#, options: [])
    private static let mentionsRegex = try? NSRegularExpression(pattern: #"@([^\s@:：，,。！!?？]{1,24})"#, options: [])

    private struct Evidence {
        let nameScore: Int
        let textScore: Int
        let automated: Bool
        let identifiesItself: Bool
        let actsLikePet: Bool
        let mentionsOwner: Bool
        let reportsForOwner: Bool
        let hasPetProfile: Bool
        let level: Int
        let vipType: Int
    }

    private static func matches(_ signal: Signal, _ text: String) -> Bool {
        guard let regex = signal.regex else { return false }
        return regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)) != nil
    }

    private static func score(_ signals: [Signal], _ text: String) -> Int {
        signals.reduce(0) { $0 + (matches($1, text) ? $1.weight : 0) }
    }

    private static func detection(_ raw: String) -> String {
        raw.replacingOccurrences(of: "\u{200B}", with: "")
            .replacingOccurrences(of: "\u{200C}", with: "")
            .replacingOccurrences(of: "\u{200D}", with: "")
            .replacingOccurrences(of: "\u{FEFF}", with: "")
            .replacingOccurrences(of: "\u{00A0}", with: " ")
            .replacingOccurrences(of: "\u{3000}", with: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static func mentionTargets(_ text: String) -> [String] {
        guard let regex = mentionsRegex else { return [] }
        let ns = text as NSString
        return regex.matches(in: text, range: NSRange(location: 0, length: ns.length)).compactMap { match in
            guard match.numberOfRanges > 1 else { return nil }
            let range = match.range(at: 1)
            return range.location != NSNotFound ? ns.substring(with: range) : nil
        }
    }

    private static func makeEvidence(_ reply: CommentReply) -> Evidence {
        let rawName = reply.member?.uname ?? ""
        let rawText = reply.content?.message ?? ""
        let name = detection(rawName)
        let text = detection(rawText)
        let automated = matches(automatedSignature, text)
        let identifiesItself = matches(selfIdentity, text) || matches(explicitAiIdentity, text)
        let actsLikePet = matches(petAction, text)
        var core = ""
        if matches(petNickname, name), let filler = nicknameFiller {
            core = filler.stringByReplacingMatches(in: name, range: NSRange(name.startIndex..., in: name), withTemplate: "")
        }
        var mentionsOwner = false
        if core.count >= 2 {
            let chars = Array(core)
            var windows: [String] = []
            for index in 0..<(chars.count - 1) { windows.append(String(chars[index...index + 1])) }
            mentionsOwner = mentionTargets(text).contains { target in target != name && windows.contains { target.contains($0) } }
        }
        let reportsForOwner = mentionsOwner && matches(ownerReport, text)
        let nameScore = min(55, score(nameSignals, name))
        var textScore = score(textSignals, text)
        if identifiesItself { textScore += 50 }
        if actsLikePet { textScore += 28 }
        if mentionsOwner { textScore += 25 }
        if textScore < 40 { textScore += score(humanSignals, text) }
        textScore = min(75, max(-20, textScore))
        let hasPetProfile = nameScore >= 22 && matches(profilePetIdentity, text) && matches(profileOwner, text)
        return Evidence(nameScore: nameScore, textScore: textScore, automated: automated, identifiesItself: identifiesItself, actsLikePet: actsLikePet, mentionsOwner: mentionsOwner, reportsForOwner: reportsForOwner, hasPetProfile: hasPetProfile, level: reply.member?.level?.value ?? 0, vipType: reply.member?.vipType?.value ?? 0)
    }

    /// 返回被判定为 AI/机器人回复的作者 UID 集合
    static func detectAuthors(_ replies: [CommentReply]) -> Set<Int> {
        var grouped: [Int: [Evidence]] = [:]
        func visit(_ reply: CommentReply) {
            if let mid = reply.mid?.value, mid > 0 {
                grouped[mid, default: []].append(makeEvidence(reply))
            }
            for child in reply.replies ?? [] { visit(child) }
        }
        for reply in replies { visit(reply) }
        var result = Set<Int>()
        for (mid, evidenceList) in grouped {
            guard let first = evidenceList.first else { continue }
            let nameScore = first.nameScore
            let bestText = evidenceList.map(\.textScore).max() ?? 0
            let automated = evidenceList.contains { $0.automated }
            let hasPetProfile = nameScore >= 22 && evidenceList.contains { $0.hasPetProfile }
            let strong = automated || hasPetProfile || evidenceList.contains { item in
                (item.identifiesItself && (nameScore >= 22 || item.actsLikePet))
                    || item.reportsForOwner
                    || (item.mentionsOwner && item.actsLikePet)
            }
            guard strong else { continue }
            var score = nameScore + max(0, bestText)
            if automated { score += 30 }
            switch first.level {
            case 1, 2: score += 14
            case 3: score += 6
            default: if first.level >= 6 { score -= 10 }
            }
            if first.vipType > 0 { score -= 6 }
            if evidenceList.count >= 3 { score += 15 }
            let positive = evidenceList.map { max(0, $0.textScore) }.reduce(0, +) - max(0, bestText)
            if positive >= 20 { score += 8 }
            if score >= 60 { result.insert(mid) }
        }
        return result
    }
}
