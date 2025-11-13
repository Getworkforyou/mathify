import Foundation

struct ElementMatcher {
    let tag: String?
    let attribute: String?

    init(tag: String? = nil, attribute: String? = nil) {
        self.tag = tag
        self.attribute = attribute
    }

    func matches(_ element: ScannedElement) -> Bool {
        if let tag = tag {
            if !element.name.hasSuffix(":\(tag)") && element.name != tag {
                return false
            }
        }

        if let attribute = attribute {
            let hasAttribute = element.attributes.keys.contains { key in
                key.hasSuffix(":\(attribute)") || key == attribute
            }
            if !hasAttribute {
                return false
            }
        }

        return true
    }
}

struct ScannedElement {
    let name: String
    let attributes: [String: String]
    let content: String
    let startPosition: Position
    let endPosition: Position

    struct Position: Equatable {
        let line: Int
        let column: Int
    }
}

struct Replacement {
    let element: String
    let mathSource: String?
    let posStart: [Int]
    let posEnd: [Int]
    let node: XMLNode
    var substitution: String?

    struct XMLNode {
        let name: String
        let attributes: [String: String]
    }
}

class XMLScanner: NSObject, XMLParserDelegate {
    private var matches: [ScannedElement] = []
    private var matchers: [ElementMatcher]
    private var onMatch: (ScannedElement) -> Void

    private var currentElement: String?
    private var currentAttributes: [String: String] = [:]
    private var contentBuffer = ""
    private var elementStack: [(name: String, line: Int, column: Int)] = []
    private var currentLine = 1
    private var currentColumn = 1

    init(matchers: [ElementMatcher], onMatch: @escaping (ScannedElement) -> Void) {
        self.matchers = matchers
        self.onMatch = onMatch
    }

    func parser(_ parser: XMLParser, didStartElement elementName: String,
                namespaceURI: String?, qualifiedName: String?,
                attributes attributeDict: [String: String]) {
        elementStack.append((elementName, parser.lineNumber, parser.columnNumber))

        // Check if this element matches any of our matchers
        let tempElement = ScannedElement(
            name: elementName,
            attributes: attributeDict,
            content: "",
            startPosition: ScannedElement.Position(line: parser.lineNumber, column: parser.columnNumber),
            endPosition: ScannedElement.Position(line: 0, column: 0)
        )

        for matcher in matchers {
            if matcher.matches(tempElement) {
                currentElement = elementName
                currentAttributes = attributeDict
                contentBuffer = ""
                break
            }
        }
    }

    func parser(_ parser: XMLParser, foundCharacters string: String) {
        if currentElement != nil {
            contentBuffer += string
        }
    }

    func parser(_ parser: XMLParser, foundCDATA CDATABlock: Data) {
        if currentElement != nil, let string = String(data: CDATABlock, encoding: .utf8) {
            contentBuffer += string
        }
    }

    func parser(_ parser: XMLParser, didEndElement elementName: String,
                namespaceURI: String?, qualifiedName: String?) {
        if let current = currentElement, current == elementName {
            let startPos = elementStack.last!
            let scannedElement = ScannedElement(
                name: elementName,
                attributes: currentAttributes,
                content: contentBuffer,
                startPosition: ScannedElement.Position(line: startPos.line, column: startPos.column),
                endPosition: ScannedElement.Position(line: parser.lineNumber, column: parser.columnNumber)
            )

            onMatch(scannedElement)

            currentElement = nil
            currentAttributes = [:]
            contentBuffer = ""
        }

        if !elementStack.isEmpty {
            elementStack.removeLast()
        }
    }

    func parser(_ parser: XMLParser, parseErrorOccurred parseError: Error) {
        // Handle parse errors
        print("Parse error: \(parseError.localizedDescription)")
    }
}

func escapeXML(_ unsafe: String) -> String {
    var safe = unsafe
    safe = safe.replacingOccurrences(of: "&", with: "&amp;")
    safe = safe.replacingOccurrences(of: "<", with: "&lt;")
    safe = safe.replacingOccurrences(of: ">", with: "&gt;")
    safe = safe.replacingOccurrences(of: "'", with: "&apos;")
    safe = safe.replacingOccurrences(of: "\"", with: "&quot;")
    return safe
}
