# Mathify

A Swift-based tool for converting mathematical equations in XHTML files.

## Overview

Mathify processes XHTML files to convert mathematical equations (LaTeX and MathML) into various output formats (HTML, SVG, or MathML) and optionally highlights code syntax.

**Note:** This is a pure Swift implementation that provides basic math rendering capabilities. For more advanced math rendering features, consider using specialized math rendering libraries.

## Features

- ✅ Convert LaTeX math expressions to HTML, SVG, or MathML
- ✅ Convert MathML equations between formats
- ✅ Syntax highlighting for code blocks in multiple languages
- ✅ Batch processing for efficient conversion of large files
- ✅ Streaming file processing for memory efficiency
- ✅ Line numbering support for code blocks

## Requirements

- Swift 5.9 or later
- macOS 13.0+ (or compatible Linux distribution with Swift installed)

## Installation

### Building from Source

```bash
# Clone the repository
git clone https://github.com/openstax/mathify.git
cd mathify

# Build the project
swift build -c release

# The executable will be at .build/release/mathify
```

### Installing Globally

```bash
# Build and copy to a location in your PATH
swift build -c release
cp .build/release/mathify /usr/local/bin/
```

## Usage

### Basic Usage

```bash
mathify --xhtml input.xhtml --output output.xhtml
```

### With Custom CSS

```bash
mathify --xhtml input.xhtml --css style.css --output output.xhtml
```

### Specify Output Format

```bash
# HTML output (default)
mathify -i input.xhtml -o output.xhtml --format html

# SVG output
mathify -i input.xhtml -o output.xhtml --format svg

# MathML output
mathify -i input.xhtml -o output.xhtml --format mathml
```

### Enable Code Highlighting

```bash
mathify -i input.xhtml -o output.xhtml --highlight
```

### Adjust Batch Size

```bash
mathify -i input.xhtml -o output.xhtml --batch-size 5000
```

### Verbose Logging

```bash
mathify -i input.xhtml -o output.xhtml --verbose
```

## Command Line Options

```
OPTIONS:
  -i, --xhtml <xhtml>         Input XHTML file (required)
  -c, --css <css>             Input CSS file (optional)
  -o, --output <output>       Output XHTML file (required)
  -f, --format <format>       Output format: html, svg, mathml (default: html)
  -b, --batch-size <size>     Number of math elements to convert as a batch (default: 3000)
  --highlight                 Enable code highlighting
  --verbose                   Enable verbose logging
  -h, --help                  Show help information
  --version                   Show version information
```

## Supported Features

### Math Conversion

The Swift implementation provides basic support for:

**LaTeX:**
- Fractions: `\frac{num}{den}`
- Superscripts: `^{...}` or `^x`
- Subscripts: `_{...}` or `_x`
- Greek letters: `\alpha`, `\beta`, `\gamma`, etc.
- Mathematical operators: `\times`, `\div`, `\pm`, `\leq`, `\geq`, etc.
- Square roots: `\sqrt{...}`
- Common symbols: `\infty`, `\sum`, `\int`, etc.

**MathML:**
- Native MathML pass-through for `mathml` output format
- Basic MathML to HTML/SVG conversion

### Code Highlighting

Supported languages:
- Swift
- Python
- JavaScript
- Java
- C/C++
- Ruby

Features:
- Keyword highlighting
- String highlighting
- Comment highlighting
- Number highlighting
- Optional line numbering

## Project Structure

```
Mathify/
├── Package.swift                    # Swift Package Manager manifest
├── Sources/
│   └── Mathify/
│       ├── main.swift              # CLI entry point
│       ├── Logger.swift            # Logging utilities
│       ├── Converter.swift         # Main conversion orchestrator
│       ├── MathConverter.swift     # Math rendering engine
│       ├── CodeHighlighter.swift   # Syntax highlighting
│       ├── XMLScanner.swift        # XML parsing utilities
│       └── FileReplacer.swift      # Streaming file processor
└── Tests/
    └── MathifyTests/
        └── MathifyTests.swift      # Unit tests
```

## Development

### Running Tests

```bash
swift test
```

### Running in Debug Mode

```bash
swift run mathify --xhtml input.xhtml --output output.xhtml --verbose
```

### Building for Release

```bash
swift build -c release
```

## Limitations

This is a pure Swift implementation with basic math rendering capabilities. It does not match the full feature set of MathJax. For production use with complex mathematical equations, consider:

1. Using the original Node.js version with MathJax
2. Extending this implementation with more comprehensive LaTeX parsing
3. Integrating with specialized math rendering libraries

## Migration from Node.js Version

The Swift version maintains API compatibility with the Node.js version:

**Before (Node.js):**
```bash
node start.js -i input.xhtml -o output.xhtml -f html
```

**After (Swift):**
```bash
mathify -i input.xhtml -o output.xhtml -f html
```

All command-line options remain the same.

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

See [LICENSE](LICENSE) file for details.

## Acknowledgments

This Swift implementation is based on the original Node.js/MathJax version developed by OpenStax.
