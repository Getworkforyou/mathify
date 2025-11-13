import Foundation

struct CodeHighlighter {
    static func highlight(code: String, language: String, lineNumbers: Bool = false) -> String {
        let highlightedCode = highlightSyntax(code: code, language: language.lowercased())

        if lineNumbers {
            return addLineNumbers(to: highlightedCode)
        }

        return highlightedCode
    }

    private static func highlightSyntax(code: String, language: String) -> String {
        switch language {
        case "swift":
            return highlightSwift(code)
        case "python", "py":
            return highlightPython(code)
        case "javascript", "js":
            return highlightJavaScript(code)
        case "java":
            return highlightJava(code)
        case "c", "cpp", "c++":
            return highlightC(code)
        case "ruby", "rb":
            return highlightRuby(code)
        default:
            return escapeXML(code)
        }
    }

    private static func highlightSwift(_ code: String) -> String {
        var result = escapeXML(code)

        let keywords = [
            "func", "var", "let", "class", "struct", "enum", "protocol",
            "extension", "if", "else", "for", "while", "switch", "case",
            "return", "import", "guard", "defer", "throw", "try", "catch",
            "public", "private", "internal", "fileprivate", "open",
            "static", "final", "override", "mutating", "async", "await"
        ]

        result = highlightKeywords(result, keywords: keywords)
        result = highlightStrings(result)
        result = highlightComments(result)
        result = highlightNumbers(result)

        return result
    }

    private static func highlightPython(_ code: String) -> String {
        var result = escapeXML(code)

        let keywords = [
            "def", "class", "if", "else", "elif", "for", "while",
            "return", "import", "from", "as", "with", "try", "except",
            "finally", "raise", "yield", "lambda", "pass", "break",
            "continue", "global", "nonlocal", "async", "await"
        ]

        result = highlightKeywords(result, keywords: keywords)
        result = highlightStrings(result)
        result = highlightComments(result, commentStyle: .hash)
        result = highlightNumbers(result)

        return result
    }

    private static func highlightJavaScript(_ code: String) -> String {
        var result = escapeXML(code)

        let keywords = [
            "function", "var", "let", "const", "class", "if", "else",
            "for", "while", "switch", "case", "return", "import", "export",
            "default", "new", "this", "typeof", "instanceof", "async", "await",
            "try", "catch", "finally", "throw"
        ]

        result = highlightKeywords(result, keywords: keywords)
        result = highlightStrings(result)
        result = highlightComments(result)
        result = highlightNumbers(result)

        return result
    }

    private static func highlightJava(_ code: String) -> String {
        var result = escapeXML(code)

        let keywords = [
            "public", "private", "protected", "class", "interface", "extends",
            "implements", "if", "else", "for", "while", "switch", "case",
            "return", "import", "package", "new", "this", "super", "static",
            "final", "abstract", "try", "catch", "finally", "throw", "throws"
        ]

        result = highlightKeywords(result, keywords: keywords)
        result = highlightStrings(result)
        result = highlightComments(result)
        result = highlightNumbers(result)

        return result
    }

    private static func highlightC(_ code: String) -> String {
        var result = escapeXML(code)

        let keywords = [
            "int", "char", "float", "double", "void", "struct", "typedef",
            "if", "else", "for", "while", "switch", "case", "return",
            "include", "define", "ifdef", "ifndef", "endif", "static",
            "const", "extern", "sizeof", "break", "continue"
        ]

        result = highlightKeywords(result, keywords: keywords)
        result = highlightStrings(result)
        result = highlightComments(result)
        result = highlightNumbers(result)

        return result
    }

    private static func highlightRuby(_ code: String) -> String {
        var result = escapeXML(code)

        let keywords = [
            "def", "class", "module", "if", "else", "elsif", "unless",
            "for", "while", "until", "case", "when", "return", "yield",
            "require", "include", "extend", "attr_reader", "attr_writer",
            "attr_accessor", "begin", "rescue", "ensure", "end"
        ]

        result = highlightKeywords(result, keywords: keywords)
        result = highlightStrings(result)
        result = highlightComments(result, commentStyle: .hash)
        result = highlightNumbers(result)

        return result
    }

    private static func highlightKeywords(_ code: String, keywords: [String]) -> String {
        var result = code
        for keyword in keywords {
            let pattern = "\\b\(keyword)\\b"
            result = result.replacingOccurrences(
                of: pattern,
                with: "<span class=\"hljs-keyword\">\(keyword)</span>",
                options: .regularExpression
            )
        }
        return result
    }

    private static func highlightStrings(_ code: String) -> String {
        var result = code

        // Double-quoted strings
        result = result.replacingOccurrences(
            of: #"\"([^\"\\]*(\\.[^\"\\]*)*)\""#,
            with: "<span class=\"hljs-string\">\"$1\"</span>",
            options: .regularExpression
        )

        // Single-quoted strings
        result = result.replacingOccurrences(
            of: #"'([^'\\]*(\\.[^'\\]*)*)'"#,
            with: "<span class=\"hljs-string\">'$1'</span>",
            options: .regularExpression
        )

        return result
    }

    private enum CommentStyle {
        case slashSlash  // //
        case hash        // #
    }

    private static func highlightComments(_ code: String, commentStyle: CommentStyle = .slashSlash) -> String {
        var result = code

        // Multi-line comments /* ... */
        result = result.replacingOccurrences(
            of: #"/\*([^*]|\*[^/])*\*/"#,
            with: "<span class=\"hljs-comment\">$0</span>",
            options: .regularExpression
        )

        // Single-line comments
        let commentChar = commentStyle == .hash ? "#" : "//"
        let pattern = "\(commentChar).*$"
        result = result.replacingOccurrences(
            of: pattern,
            with: "<span class=\"hljs-comment\">$0</span>",
            options: [.regularExpression, .anchorsMatchLines]
        )

        return result
    }

    private static func highlightNumbers(_ code: String) -> String {
        return code.replacingOccurrences(
            of: #"\b\d+\.?\d*\b"#,
            with: "<span class=\"hljs-number\">$0</span>",
            options: .regularExpression
        )
    }

    private static func addLineNumbers(to code: String) -> String {
        let lines = code.components(separatedBy: .newlines)
        var html = "<table class=\"hljs-ln\">"

        for (index, line) in lines.enumerated() {
            let lineNumber = index + 1
            let lineContent = line.isEmpty ? " " : line

            html += """
            <tr>
                <td class="hljs-ln-line hljs-ln-numbers" data-line-number="\(lineNumber)">
                    <div class="hljs-ln-n" data-line-number="\(lineNumber)">\(lineNumber)</div>
                </td>
                <td class="hljs-ln-line hljs-ln-code" data-line-number="\(lineNumber)">
                    \(lineContent)
                </td>
            </tr>
            """
        }

        html += "</table>"
        return html
    }

    static func generateHighlightCSS() -> String {
        return """
        .hljs-keyword { color: #0000FF; font-weight: bold; }
        .hljs-string { color: #008000; }
        .hljs-comment { color: #808080; font-style: italic; }
        .hljs-number { color: #098658; }
        .hljs-ln { border-collapse: collapse; width: 100%; }
        .hljs-ln-line { padding: 0; }
        .hljs-ln-numbers { text-align: right; padding-right: 10px; color: #999; user-select: none; }
        .hljs-ln-code { padding-left: 10px; }
        """
    }
}
