import Foundation

class Converter {
    private let logger: Logger

    enum StatusCode: Int32 {
        case ok = 0
        case error = 111
    }

    init(logger: Logger) {
        self.logger = logger
    }

    func convertMathMLElements(
        inputPath: URL,
        cssPath: URL?,
        outputPath: URL,
        outputFormat: OutputFormat,
        batchSize: Int,
        highlight: Bool
    ) async throws -> Int32 {
        let startTime = Date()

        // Check that files exist
        guard FileManager.default.fileExists(atPath: inputPath.path) else {
            logger.error("Input XHTML file not found: \"\(inputPath.path)\"")
            return StatusCode.error.rawValue
        }

        if let cssPath = cssPath {
            guard FileManager.default.fileExists(atPath: cssPath.path) else {
                logger.error("Input CSS file not found: \"\(cssPath.path)\"")
                return StatusCode.error.rawValue
            }
        }

        logger.info("Opening XHTML file (may take a few minutes)")
        logger.debug("Opening \"\(inputPath.path)\"")

        // Scan XML for elements to process
        var mathEntries: [Replacement] = []
        var codeEntries: [ScannedElement] = []
        var headElement: ScannedElement?

        do {
            (mathEntries, codeEntries, headElement) = try await scanXMLFile(
                inputPath: inputPath,
                outputFormat: outputFormat,
                highlight: highlight
            )
        } catch {
            logger.error("Failed to scan XML file: \(error.localizedDescription)")
            return StatusCode.error.rawValue
        }

        logger.debug("Parsed \"\(inputPath.path)\"")
        logger.info("Found \(mathEntries.count) math elements and \(codeEntries.count) code elements")

        // Process code highlighting
        if highlight {
            await processCodeHighlighting(&codeEntries)
        }

        // Convert math elements in batches
        var allCSS = Set<String>()
        let mathConverter = MathConverter(logger: logger, outputFormat: outputFormat)

        let totalBatches = Int(ceil(Double(mathEntries.count) / Double(batchSize)))
        for batchIndex in 0..<totalBatches {
            let start = batchIndex * batchSize
            let end = min(start + batchSize, mathEntries.count)

            logger.info("Converting math elements \(start) to \(end) of \(mathEntries.count)")

            do {
                let batchEntries = Array(mathEntries[start..<end])
                let (convertedEntries, css) = try await mathConverter.convertBatch(batchEntries)

                // Update the entries with converted results
                for (index, entry) in convertedEntries.enumerated() {
                    mathEntries[start + index] = entry
                }

                allCSS.formUnion(css)
            } catch {
                logger.error("Failed to convert math batch: \(error.localizedDescription)")
                return StatusCode.error.rawValue
            }
        }

        // Build final replacements list
        var replacements: [FileReplacer.Replacement] = []

        // Add math replacements
        for entry in mathEntries {
            guard let substitution = entry.substitution else { continue }
            replacements.append(FileReplacer.Replacement(
                posStart: (line: entry.posStart[0], column: entry.posStart[1]),
                posEnd: (line: entry.posEnd[0], column: entry.posEnd[1]),
                substitution: substitution
            ))
        }

        // Add code replacements
        for entry in codeEntries {
            if let substitution = getCodeSubstitution(for: entry, highlight: highlight) {
                replacements.append(FileReplacer.Replacement(
                    posStart: (line: entry.startPosition.line, column: entry.startPosition.column),
                    posEnd: (line: entry.endPosition.line, column: entry.endPosition.column),
                    substitution: substitution
                ))
            }
        }

        // Add head element with CSS if needed
        if let head = headElement, outputFormat == .html {
            let cssContent = ([allCSS] + [Set([CodeHighlighter.generateHighlightCSS()])])
                .flatMap { $0 }
                .joined(separator: "\n")

            let headContent = head.content.replacingOccurrences(of: "</head>", with: "")
            let headSubstitution = """
            <head>\(headContent)<style><![CDATA[
            \(cssContent)
            ]]></style></head>
            """

            replacements.append(FileReplacer.Replacement(
                posStart: (line: head.startPosition.line, column: head.startPosition.column),
                posEnd: (line: head.endPosition.line, column: head.endPosition.column),
                substitution: headSubstitution
            ))
        }

        // Write output file with replacements
        logger.info("Updating content...")
        do {
            try FileReplacer.processFile(
                inputURL: inputPath,
                outputURL: outputPath,
                replacements: replacements
            )
        } catch {
            logger.error("Failed to write output file: \(error.localizedDescription)")
            return StatusCode.error.rawValue
        }

        logger.info("Content saved. Open \"\(outputPath.path)\" to see converted file.")

        let duration = Date().timeIntervalSince(startTime)
        if duration > 60 {
            let minutes = Int(duration / 60)
            let seconds = Int(duration.truncatingRemainder(dividingBy: 60))
            logger.debug("Script was running for: \(minutes) minutes and \(seconds) seconds.")
        } else {
            logger.debug("Script was running for: \(String(format: "%.2f", duration)) seconds.")
        }

        return StatusCode.ok.rawValue
    }

    private func scanXMLFile(
        inputPath: URL,
        outputFormat: OutputFormat,
        highlight: Bool
    ) async throws -> ([Replacement], [ScannedElement], ScannedElement?) {
        var mathEntries: [Replacement] = []
        var codeEntries: [ScannedElement] = []
        var headElement: ScannedElement?

        // Build matchers
        var matchers: [ElementMatcher] = [
            ElementMatcher(attribute: "data-math")
        ]

        if outputFormat == .html {
            matchers.append(ElementMatcher(tag: "head"))
        }

        if outputFormat != .mathml {
            matchers.append(ElementMatcher(tag: "math"))
        }

        if highlight {
            matchers.append(ElementMatcher(tag: "pre", attribute: "data-lang"))
            matchers.append(ElementMatcher(tag: "pre", attribute: "lang"))
            matchers.append(ElementMatcher(tag: "code", attribute: "data-lang"))
            matchers.append(ElementMatcher(tag: "code", attribute: "lang"))
        }

        // Read and parse file
        guard let data = try? Data(contentsOf: inputPath) else {
            throw ConverterError.cannotReadFile
        }

        let parser = XMLParser(data: data)
        let scanner = XMLScanner(matchers: matchers) { element in
            if element.name.hasSuffix("math") || element.attributes.keys.contains("data-math") {
                let mathSource = element.attributes["data-math"] ?? element.content
                let replacement = Replacement(
                    element: element.content,
                    mathSource: mathSource,
                    posStart: [element.startPosition.line, element.startPosition.column],
                    posEnd: [element.endPosition.line, element.endPosition.column],
                    node: Replacement.XMLNode(name: element.name, attributes: element.attributes),
                    substitution: nil
                )
                mathEntries.append(replacement)
            } else if element.name.hasSuffix("head") {
                headElement = element
            } else {
                codeEntries.append(element)
            }
        }

        parser.delegate = scanner
        guard parser.parse() else {
            if let error = parser.parserError {
                throw error
            }
            throw ConverterError.parseFailed
        }

        return (mathEntries, codeEntries, headElement)
    }

    private func processCodeHighlighting(_ codeEntries: inout [ScannedElement]) async {
        // Code highlighting is handled in getCodeSubstitution
    }

    private func getCodeSubstitution(for element: ScannedElement, highlight: Bool) -> String? {
        guard highlight else { return nil }

        let language = element.attributes["data-lang"] ?? element.attributes["lang"] ?? "text"
        let hasLineNumbers = element.attributes["class"]?.contains("line-numbering") ?? false
        let code = element.content

        return CodeHighlighter.highlight(
            code: code,
            language: language,
            lineNumbers: hasLineNumbers
        )
    }
}

enum ConverterError: Error {
    case cannotReadFile
    case parseFailed
}
