import XCTest
@testable import Mathify

final class MathifyTests: XCTestCase {
    func testXMLEscaping() {
        let input = "<test>\"quoted\" & 'single'"
        let expected = "&lt;test&gt;&quot;quoted&quot; &amp; &apos;single&apos;"
        XCTAssertEqual(escapeXML(input), expected)
    }

    func testElementMatcher() {
        let matcher = ElementMatcher(tag: "math")
        let element = ScannedElement(
            name: "math",
            attributes: [:],
            content: "",
            startPosition: ScannedElement.Position(line: 1, column: 1),
            endPosition: ScannedElement.Position(line: 1, column: 10)
        )
        XCTAssertTrue(matcher.matches(element))
    }

    func testElementMatcherWithAttribute() {
        let matcher = ElementMatcher(attribute: "data-math")
        let element = ScannedElement(
            name: "div",
            attributes: ["data-math": "x^2"],
            content: "",
            startPosition: ScannedElement.Position(line: 1, column: 1),
            endPosition: ScannedElement.Position(line: 1, column: 10)
        )
        XCTAssertTrue(matcher.matches(element))
    }

    func testCodeHighlighterBasic() {
        let code = "let x = 42"
        let highlighted = CodeHighlighter.highlight(code: code, language: "swift", lineNumbers: false)
        XCTAssertTrue(highlighted.contains("hljs-keyword"))
    }

    func testCodeHighlighterWithLineNumbers() {
        let code = "print('hello')"
        let highlighted = CodeHighlighter.highlight(code: code, language: "python", lineNumbers: true)
        XCTAssertTrue(highlighted.contains("hljs-ln"))
        XCTAssertTrue(highlighted.contains("data-line-number"))
    }

    func testLoggerLevels() {
        let debugLogger = Logger(level: .debug)
        let errorLogger = Logger(level: .error)

        // These should not crash
        debugLogger.debug("Debug message")
        debugLogger.info("Info message")
        errorLogger.error("Error message")
    }

    func testOutputFormat() {
        XCTAssertEqual(OutputFormat.html.rawValue, "html")
        XCTAssertEqual(OutputFormat.svg.rawValue, "svg")
        XCTAssertEqual(OutputFormat.mathml.rawValue, "mathml")
    }
}
