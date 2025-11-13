import Foundation
import ArgumentParser

@main
struct Mathify: AsyncParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "mathify",
        abstract: "Convert mathematical equations in XHTML files",
        version: "1.0.0"
    )

    @Option(name: [.short, .long], help: "Input XHTML file")
    var xhtml: String

    @Option(name: [.short, .long], help: "Input CSS file (optional)")
    var css: String?

    @Option(name: [.short, .long], help: "Output XHTML file")
    var output: String

    @Option(name: [.short, .long], help: "Output format: html, svg, mathml (default: html)")
    var format: OutputFormat = .html

    @Option(name: [.short, .long], help: "Number of math elements to convert as a batch (default: 3000)")
    var batchSize: Int = 3000

    @Flag(name: .long, help: "Enable code highlighting")
    var highlight: Bool = false

    @Flag(name: .long, help: "Enable verbose logging")
    var verbose: Bool = false

    func validate() throws {
        guard xhtml.hasSuffix(".xhtml") else {
            throw ValidationError("Input file must end with '.xhtml' so it's parsed as XML (strict) rather than HTML")
        }

        guard output.hasSuffix(".xhtml") else {
            throw ValidationError("Output file must end with '.xhtml'")
        }

        guard batchSize > 0 else {
            throw ValidationError("Batch size must be a positive integer")
        }
    }

    mutating func run() async throws {
        let logger = Logger(level: verbose ? .debug : .info)
        let inputURL = URL(fileURLWithPath: xhtml)
        let outputURL = URL(fileURLWithPath: output)
        let cssURL = css.map { URL(fileURLWithPath: $0) }

        let converter = Converter(logger: logger)

        logger.info("Converting Math using XHTML=\"\(xhtml)\" and CSS=\"\(css ?? "none")\"")

        let exitCode = try await converter.convertMathMLElements(
            inputPath: inputURL,
            cssPath: cssURL,
            outputPath: outputURL,
            outputFormat: format,
            batchSize: batchSize,
            highlight: highlight
        )

        if exitCode != 0 {
            throw ExitCode(exitCode)
        }
    }
}

enum OutputFormat: String, ExpressibleByArgument {
    case html
    case svg
    case mathml
}
