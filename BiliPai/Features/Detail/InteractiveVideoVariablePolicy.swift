import Foundation

/// 上游 InteractiveVideoVariablePolicy.kt 的 Swift 对照：互动视频变量表达式词法/语法解析、条件求值与原生赋值动作执行。
private enum InteractiveTokenType { case number, variable, plus, minus, star, slash, lparen, rparen, ge, le, gt, lt, eq, neq, and, or, eof }

private struct InteractiveToken {
    let type: InteractiveTokenType
    let text: String
    var numberValue: Double? = nil
}

private final class InteractiveExpressionParser {
    private let tokens: [InteractiveToken]
    private let variables: [String: Double]
    private var position = 0

    init(tokens: [InteractiveToken], variables: [String: Double]) {
        self.tokens = tokens
        self.variables = variables
    }

    func parseBooleanExpression() -> Bool? {
        guard let value = parseOrExpression() else { return nil }
        return currentType() == .eof ? value : nil
    }

    func parseArithmeticExpression() -> Double? {
        guard let value = parseAddSubtract() else { return nil }
        return currentType() == .eof ? value : nil
    }

    private func parseOrExpression() -> Bool? {
        guard var result = parseAndExpression() else { return nil }
        while match(.or) {
            guard let right = parseAndExpression() else { return nil }
            result = result || right
        }
        return result
    }

    private func parseAndExpression() -> Bool? {
        guard var result = parseBooleanPrimary() else { return nil }
        while match(.and) {
            guard let right = parseBooleanPrimary() else { return nil }
            result = result && right
        }
        return result
    }

    private func parseBooleanPrimary() -> Bool? {
        let comparisonStart = position
        if let comparisonResult = parseComparisonFromArithmetic() { return comparisonResult }
        position = comparisonStart
        if match(.lparen) {
            guard let nested = parseOrExpression() else { return nil }
            if !match(.rparen) { return nil }
            return nested
        }
        return nil
    }

    private func parseComparisonFromArithmetic() -> Bool? {
        guard let left = parseAddSubtract() else { return nil }
        guard let op = parseComparisonOperator() else { return left != 0 }
        guard let right = parseAddSubtract() else { return nil }
        switch op {
        case .ge: return left >= right
        case .le: return left <= right
        case .gt: return left > right
        case .lt: return left < right
        case .eq: return left == right
        case .neq: return left != right
        default: return false
        }
    }

    private func parseComparisonOperator() -> InteractiveTokenType? {
        let type = currentType()
        switch type {
        case .ge, .le, .gt, .lt, .eq, .neq:
            position += 1
            return type
        default: return nil
        }
    }

    private func parseAddSubtract() -> Double? {
        guard var result = parseMultiplyDivide() else { return nil }
        while true {
            if match(.plus) {
                guard let right = parseMultiplyDivide() else { return nil }
                result += right
            } else if match(.minus) {
                guard let right = parseMultiplyDivide() else { return nil }
                result -= right
            } else { return result }
        }
    }

    private func parseMultiplyDivide() -> Double? {
        guard var result = parseUnary() else { return nil }
        while true {
            if match(.star) {
                guard let right = parseUnary() else { return nil }
                result *= right
            } else if match(.slash) {
                guard let right = parseUnary() else { return nil }
                if right == 0 { return 0 }
                result /= right
            } else { return result }
        }
    }

    private func parseUnary() -> Double? {
        if match(.plus) { return parseUnary() }
        if match(.minus) { return parseUnary().map { -$0 } }
        return parsePrimaryValue()
    }

    private func parsePrimaryValue() -> Double? {
        if match(.lparen) {
            guard let nested = parseAddSubtract() else { return nil }
            if !match(.rparen) { return nil }
            return nested
        }
        switch currentType() {
        case .number:
            let value = currentToken().numberValue
            position += 1
            return value
        case .variable:
            let name = currentToken().text
            position += 1
            return variables[name] ?? 0
        default: return nil
        }
    }

    private func match(_ type: InteractiveTokenType) -> Bool {
        if currentType() != type { return false }
        position += 1
        return true
    }

    private func currentType() -> InteractiveTokenType { currentToken().type }

    private func currentToken() -> InteractiveToken {
        position < tokens.count ? tokens[position] : InteractiveToken(type: .eof, text: "")
    }
}

private func isInteractiveVariableChar(_ ch: Character) -> Bool {
    ch.isLetter || ch.isNumber || ch == "_"
}

private func tokenizeInteractiveExpression(_ input: String) -> [InteractiveToken]? {
    let chars = Array(input)
    var tokens: [InteractiveToken] = []
    var index = 0
    while index < chars.count {
        let ch = chars[index]
        if ch.isWhitespace { index += 1; continue }
        let next: Character? = index + 1 < chars.count ? chars[index + 1] : nil
        if ch == "&" && next == "&" { tokens.append(InteractiveToken(type: .and, text: "&&")); index += 2; continue }
        if ch == "|" && next == "|" { tokens.append(InteractiveToken(type: .or, text: "||")); index += 2; continue }
        if ch == ">" && next == "=" { tokens.append(InteractiveToken(type: .ge, text: ">=")); index += 2; continue }
        if ch == "<" && next == "=" { tokens.append(InteractiveToken(type: .le, text: "<=")); index += 2; continue }
        if ch == "=" && next == "=" { tokens.append(InteractiveToken(type: .eq, text: "==")); index += 2; continue }
        if ch == "!" && next == "=" { tokens.append(InteractiveToken(type: .neq, text: "!=")); index += 2; continue }
        switch ch {
        case "+": tokens.append(InteractiveToken(type: .plus, text: "+")); index += 1; continue
        case "-": tokens.append(InteractiveToken(type: .minus, text: "-")); index += 1; continue
        case "*": tokens.append(InteractiveToken(type: .star, text: "*")); index += 1; continue
        case "/": tokens.append(InteractiveToken(type: .slash, text: "/")); index += 1; continue
        case "(": tokens.append(InteractiveToken(type: .lparen, text: "(")); index += 1; continue
        case ")": tokens.append(InteractiveToken(type: .rparen, text: ")")); index += 1; continue
        case ">": tokens.append(InteractiveToken(type: .gt, text: ">")); index += 1; continue
        case "<": tokens.append(InteractiveToken(type: .lt, text: "<")); index += 1; continue
        default: break
        }
        if ch == "$" {
            let start = index + 1
            var end = start
            while end < chars.count && isInteractiveVariableChar(chars[end]) { end += 1 }
            if end <= start { return nil }
            tokens.append(InteractiveToken(type: .variable, text: String(chars[start..<end])))
            index = end
            continue
        }
        if ch.isNumber || ch == "." {
            let start = index
            var end = index
            var dotCount = 0
            while end < chars.count && (chars[end].isNumber || chars[end] == ".") {
                if chars[end] == "." { dotCount += 1 }
                if dotCount > 1 { return nil }
                end += 1
            }
            let raw = String(chars[start..<end])
            guard let value = Double(raw) else { return nil }
            tokens.append(InteractiveToken(type: .number, text: raw, numberValue: value))
            index = end
            continue
        }
        return nil
    }
    tokens.append(InteractiveToken(type: .eof, text: ""))
    return tokens
}

enum InteractiveVideoVariablePolicy {
    private static let nativeActionAssignRegex = try! NSRegularExpression(pattern: "^\\$([A-Za-z0-9_]+)\\s*=\\s*(.+)$")

    static func evaluateInteractiveChoiceCondition(condition: String, variables: [String: Double]) -> Bool {
        let trimmed = condition.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return true }
        if trimmed.lowercased() == "true" { return true }
        if trimmed.lowercased() == "false" { return false }
        guard let tokens = tokenizeInteractiveExpression(trimmed) else { return true }
        let parser = InteractiveExpressionParser(tokens: tokens, variables: variables)
        return parser.parseBooleanExpression() ?? true
    }

    private static func evaluateInteractiveArithmeticExpression(expression: String, variables: [String: Double]) -> Double? {
        guard let tokens = tokenizeInteractiveExpression(expression) else { return nil }
        return InteractiveExpressionParser(tokens: tokens, variables: variables).parseArithmeticExpression()
    }

    static func applyInteractiveNativeAction(nativeAction: String, variables: inout [String: Double]) {
        let statements = nativeAction.split(separator: ";", omittingEmptySubsequences: false).map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
        if statements.isEmpty { return }
        for statement in statements {
            let ns = statement as NSString
            guard let match = nativeActionAssignRegex.firstMatch(in: statement, range: NSRange(location: 0, length: ns.length)), match.numberOfRanges > 2 else { continue }
            let targetName = ns.substring(with: match.range(at: 1))
            let expression = ns.substring(with: match.range(at: 2))
            if let value = evaluateInteractiveArithmeticExpression(expression: expression, variables: variables) {
                variables[targetName] = value
            }
        }
    }
}