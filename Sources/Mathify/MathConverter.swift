import Foundation

enum MathFormat {
    case latex
    case mathML
}

struct MathConversionResult {
    let html: String?
    let svg: String?
    let mathml: String?
    let css: String?
    let errors: [String]?
}

class MathConverter {
    private let logger: Logger
    private let outputFormat: OutputFormat

    init(logger: Logger, outputFormat: OutputFormat) {
        self.logger = logger
        self.outputFormat = outputFormat
    }

    func convertBatch(_ entries: [Replacement]) async throws -> (results: [Replacement], css: Set<String>) {
        var results = entries
        var cssSet = Set<String>()
        var errors: [(Error, Replacement)] = []

        for i in 0..<entries.count {
            do {
                let entry = entries[i]
                let mathSource = entry.mathSource ?? entry.element

                let format: MathFormat = mathSource.contains("<math") || mathSource.contains("<m:math")
                    ? .mathML : .latex

                let result = try await convertMath(mathSource, format: format)

                if let errors = result.errors, !errors.isEmpty {
                    logger.error("Conversion errors: \(errors.joined(separator: ", "))")
                    throw MathConversionError.conversionFailed(errors.first ?? "Unknown error")
                }

                switch outputFormat {
                case .svg:
                    results[i].substitution = result.svg?.replacingOccurrences(of: "&nbsp;", with: "&#160;")
                case .html:
                    results[i].substitution = result.html?.replacingOccurrences(of: "&nbsp;", with: "&#160;")
                    if let css = result.css {
                        cssSet.insert(css)
                    }
                case .mathml:
                    results[i].substitution = result.mathml
                }

            } catch {
                errors.append((error, entries[i]))
            }
        }

        if !errors.isEmpty {
            for (error, entry) in errors {
                logger.error("Error converting math: \(error.localizedDescription)")
                logger.error("Element: \(entry.node.name), attributes: \(entry.node.attributes)")
            }
            throw MathConversionError.batchFailed(errors.count)
        }

        return (results, cssSet)
    }

    private func convertMath(_ source: String, format: MathFormat) async throws -> MathConversionResult {
        switch format {
        case .latex:
            return try convertLaTeX(source)
        case .mathML:
            return try convertMathML(source)
        }
    }

    private func convertLaTeX(_ latex: String) throws -> MathConversionResult {
        logger.debug("Converting LaTeX: \(latex)")

        switch outputFormat {
        case .html:
            let html = try renderLaTeXToHTML(latex)
            let css = generateMathCSS()
            return MathConversionResult(html: html, svg: nil, mathml: nil, css: css, errors: nil)

        case .svg:
            let svg = try renderLaTeXToSVG(latex)
            return MathConversionResult(html: nil, svg: svg, mathml: nil, css: nil, errors: nil)

        case .mathml:
            let mathml = try convertLaTeXToMathML(latex)
            return MathConversionResult(html: nil, svg: nil, mathml: mathml, css: nil, errors: nil)
        }
    }

    private func convertMathML(_ mathml: String) throws -> MathConversionResult {
        logger.debug("Converting MathML")

        switch outputFormat {
        case .html:
            let html = try renderMathMLToHTML(mathml)
            let css = generateMathCSS()
            return MathConversionResult(html: html, svg: nil, mathml: nil, css: css, errors: nil)

        case .svg:
            let svg = try renderMathMLToSVG(mathml)
            return MathConversionResult(html: nil, svg: svg, mathml: nil, css: nil, errors: nil)

        case .mathml:
            // Clean and normalize the MathML
            let cleaned = mathml.replacingOccurrences(of: "&nbsp;", with: "&#160;")
            return MathConversionResult(html: nil, svg: nil, mathml: cleaned, css: nil, errors: nil)
        }
    }

    // MARK: - LaTeX to HTML Conversion

    private func renderLaTeXToHTML(_ latex: String) throws -> String {
        // Basic LaTeX to HTML conversion
        // This is a simplified version - a full implementation would need a complete LaTeX parser
        var html = latex

        // Handle inline vs display mode
        let isDisplayMode = latex.hasPrefix("\\[") || latex.hasPrefix("$$")
        let tag = isDisplayMode ? "div" : "span"
        let className = isDisplayMode ? "math-display" : "math-inline"

        // Strip display mode markers
        html = html.replacingOccurrences(of: "\\[", with: "")
        html = html.replacingOccurrences(of: "\\]", with: "")
        html = html.replacingOccurrences(of: "$$", with: "")

        // Convert common LaTeX commands to HTML with proper styling
        html = convertLaTeXCommands(html)

        return "<\(tag) class=\"\(className)\">\(html)</\(tag)>"
    }

    private func convertLaTeXCommands(_ latex: String) -> String {
        var result = latex

        // Fractions: \frac{num}{den}
        result = convertFractions(result)

        // Superscripts: ^{...} or ^x
        result = convertSuperscripts(result)

        // Subscripts: _{...} or _x
        result = convertSubscripts(result)

        // Greek letters
        result = convertGreekLetters(result)

        // Mathematical operators
        result = convertOperators(result)

        // Square roots: \sqrt{...}
        result = convertSqrt(result)

        return result
    }

    private func convertFractions(_ text: String) -> String {
        let pattern = #"\\frac\{([^}]*)\}\{([^}]*)\}"#
        return text.replacingOccurrences(of: pattern,
            with: "<span class=\"frac\"><span class=\"num\">$1</span><span class=\"den\">$2</span></span>",
            options: .regularExpression)
    }

    private func convertSuperscripts(_ text: String) -> String {
        var result = text
        // Handle ^{...}
        result = result.replacingOccurrences(of: #"\^\{([^}]*)\}"#,
            with: "<sup>$1</sup>", options: .regularExpression)
        // Handle ^x
        result = result.replacingOccurrences(of: #"\^(\w)"#,
            with: "<sup>$1</sup>", options: .regularExpression)
        return result
    }

    private func convertSubscripts(_ text: String) -> String {
        var result = text
        // Handle _{...}
        result = result.replacingOccurrences(of: #"_\{([^}]*)\}"#,
            with: "<sub>$1</sub>", options: .regularExpression)
        // Handle _x
        result = result.replacingOccurrences(of: #"_(\w)"#,
            with: "<sub>$1</sub>", options: .regularExpression)
        return result
    }

    private func convertGreekLetters(_ text: String) -> String {
        let greekMap: [String: String] = [
            "\\alpha": "α", "\\beta": "β", "\\gamma": "γ", "\\delta": "δ",
            "\\epsilon": "ε", "\\zeta": "ζ", "\\eta": "η", "\\theta": "θ",
            "\\iota": "ι", "\\kappa": "κ", "\\lambda": "λ", "\\mu": "μ",
            "\\nu": "ν", "\\xi": "ξ", "\\pi": "π", "\\rho": "ρ",
            "\\sigma": "σ", "\\tau": "τ", "\\upsilon": "υ", "\\phi": "φ",
            "\\chi": "χ", "\\psi": "ψ", "\\omega": "ω",
            "\\Gamma": "Γ", "\\Delta": "Δ", "\\Theta": "Θ", "\\Lambda": "Λ",
            "\\Xi": "Ξ", "\\Pi": "Π", "\\Sigma": "Σ", "\\Phi": "Φ",
            "\\Psi": "Ψ", "\\Omega": "Ω"
        ]

        var result = text
        for (latex, unicode) in greekMap {
            result = result.replacingOccurrences(of: latex, with: unicode)
        }
        return result
    }

    private func convertOperators(_ text: String) -> String {
        let operatorMap: [String: String] = [
            "\\times": "×", "\\div": "÷", "\\pm": "±", "\\mp": "∓",
            "\\cdot": "·", "\\ast": "∗", "\\star": "⋆",
            "\\leq": "≤", "\\geq": "≥", "\\neq": "≠", "\\approx": "≈",
            "\\equiv": "≡", "\\sim": "∼", "\\simeq": "≃",
            "\\propto": "∝", "\\parallel": "∥", "\\perp": "⊥",
            "\\in": "∈", "\\notin": "∉", "\\subset": "⊂", "\\supset": "⊃",
            "\\subseteq": "⊆", "\\supseteq": "⊇",
            "\\cup": "∪", "\\cap": "∩", "\\emptyset": "∅",
            "\\infty": "∞", "\\nabla": "∇", "\\partial": "∂",
            "\\sum": "∑", "\\prod": "∏", "\\int": "∫",
            "\\rightarrow": "→", "\\leftarrow": "←", "\\leftrightarrow": "↔",
            "\\Rightarrow": "⇒", "\\Leftarrow": "⇐", "\\Leftrightarrow": "⇔"
        ]

        var result = text
        for (latex, unicode) in operatorMap {
            result = result.replacingOccurrences(of: latex, with: unicode)
        }
        return result
    }

    private func convertSqrt(_ text: String) -> String {
        return text.replacingOccurrences(of: #"\\sqrt\{([^}]*)\}"#,
            with: "<span class=\"sqrt\">√<span class=\"sqrt-content\">$1</span></span>",
            options: .regularExpression)
    }

    private func generateMathCSS() -> String {
        return """
        .math-inline { display: inline; font-style: italic; }
        .math-display { display: block; text-align: center; margin: 1em 0; font-style: italic; }
        .frac { display: inline-block; vertical-align: middle; text-align: center; }
        .frac .num { display: block; border-bottom: 1px solid currentColor; padding: 0 0.2em; }
        .frac .den { display: block; padding: 0 0.2em; }
        .sqrt { position: relative; }
        .sqrt-content { border-top: 1px solid currentColor; padding-left: 0.2em; }
        """
    }

    // MARK: - LaTeX to SVG Conversion

    private func renderLaTeXToSVG(_ latex: String) throws -> String {
        // Generate a basic SVG representation
        // This is highly simplified - a full implementation would render actual glyphs
        let text = convertLaTeXCommands(latex)
        let width = min(text.count * 10, 800)
        let height = 40

        return """
        <svg xmlns="http://www.w3.org/2000/svg" width="\(width)" height="\(height)" viewBox="0 0 \(width) \(height)">
            <text x="5" y="25" font-family="serif" font-size="16" font-style="italic">\(escapeXML(text))</text>
        </svg>
        """
    }

    // MARK: - LaTeX to MathML Conversion

    private func convertLaTeXToMathML(_ latex: String) throws -> String {
        // Basic LaTeX to MathML conversion
        // This is simplified - full implementation would need complete parser
        return """
        <math xmlns="http://www.w3.org/1998/Math/MathML">
            <mtext>\(escapeXML(latex))</mtext>
        </math>
        """
    }

    // MARK: - MathML to HTML/SVG Conversion

    private func renderMathMLToHTML(_ mathml: String) throws -> String {
        // For now, return the MathML as-is wrapped in a div
        // Modern browsers can render MathML natively
        return "<div class=\"math-mathml\">\(mathml)</div>"
    }

    private func renderMathMLToSVG(_ mathml: String) throws -> String {
        // Simplified MathML to SVG conversion
        // Extract text content from MathML and render as SVG
        let text = extractTextFromMathML(mathml)
        let width = min(text.count * 10, 800)
        let height = 40

        return """
        <svg xmlns="http://www.w3.org/2000/svg" width="\(width)" height="\(height)" viewBox="0 0 \(width) \(height)">
            <text x="5" y="25" font-family="serif" font-size="16" font-style="italic">\(escapeXML(text))</text>
        </svg>
        """
    }

    private func extractTextFromMathML(_ mathml: String) -> String {
        // Simple extraction of text content from MathML
        var text = mathml
        text = text.replacingOccurrences(of: #"<[^>]+>"#, with: "", options: .regularExpression)
        text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        return text
    }
}

enum MathConversionError: Error {
    case conversionFailed(String)
    case batchFailed(Int)
    case invalidFormat
}
