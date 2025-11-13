# Migration Guide: Node.js to Swift

This document outlines the differences between the original Node.js implementation and the new Swift implementation of Mathify.

## Overview

The Swift version is a complete rewrite in pure Swift, maintaining API compatibility with the Node.js version while providing native performance and eliminating the Node.js runtime dependency.

## Key Differences

### 1. Math Rendering

**Node.js Version:**
- Uses MathJax for comprehensive LaTeX and MathML rendering
- Supports complex math expressions and equations
- Industry-standard rendering quality

**Swift Version:**
- Custom Swift implementation for basic LaTeX and MathML
- Supports common math expressions (see supported features below)
- Suitable for simple to moderate mathematical content
- Does NOT support all MathJax features

### 2. Supported LaTeX Commands

The Swift version supports:
- ✅ Fractions: `\frac{}{}`
- ✅ Superscripts/Subscripts: `^{}`, `_{}`
- ✅ Greek letters: `\alpha`, `\beta`, `\gamma`, etc.
- ✅ Basic operators: `\times`, `\div`, `\pm`, `\leq`, `\geq`, etc.
- ✅ Square roots: `\sqrt{}`
- ✅ Common symbols: `\infty`, `\sum`, `\int`, etc.

Not supported (yet):
- ❌ Matrices and arrays
- ❌ Advanced spacing commands
- ❌ Custom macros
- ❌ Complex nested structures
- ❌ Some advanced mathematical symbols

### 3. Performance

**Node.js Version:**
- Excellent for complex math rendering
- Requires Node.js runtime (~50-100MB)
- Slower startup time

**Swift Version:**
- Fast startup time
- Native binary (~5-10MB)
- Better memory efficiency for large files
- Faster for simple math expressions

### 4. Dependencies

**Node.js Version:**
```json
{
  "mathjax": "^2.7.4",
  "mathjax-node": ">=2",
  "@xmldom/xmldom": "^0.8.7",
  "bunyan": ">=1",
  "highlight.js": "^10.5.0"
}
```

**Swift Version:**
```swift
dependencies: [
  .package(url: "https://github.com/apple/swift-argument-parser.git", from: "1.3.0"),
  .package(url: "https://github.com/drmohundro/SWXMLHash.git", from: "7.0.0"),
]
```

## Command-Line Compatibility

The Swift version maintains 100% CLI compatibility:

```bash
# Both versions support the same commands
node start.js -i input.xhtml -o output.xhtml -f html
mathify -i input.xhtml -o output.xhtml -f html

# All options work identically
--xhtml, -i      # Input file
--css, -c        # CSS file
--output, -o     # Output file
--format, -f     # Output format
--batch-size, -b # Batch size
--highlight      # Enable highlighting
--verbose        # Verbose logging
```

## Installation Comparison

### Node.js Version

```bash
npm install
node start.js --help
```

### Swift Version

```bash
swift build -c release
.build/release/mathify --help
```

## When to Use Which Version

### Use Node.js Version If:
- You need full MathJax compatibility
- Your content has complex mathematical equations
- You use advanced LaTeX features
- You're already using Node.js in your workflow

### Use Swift Version If:
- You want a native binary with no runtime dependencies
- Your math content is relatively simple
- You need better performance for simple equations
- You prefer Swift over JavaScript
- You want smaller deployment size

## Code Structure Comparison

### Node.js
```
typeset/
├── start.js          # Entry point
├── converter.js      # Main logic
├── mjnode.js         # MathJax integration
├── scan-xml.js       # XML scanning
├── paras.js          # File processing
└── hljs-line-numbers.js
```

### Swift
```
Sources/Mathify/
├── main.swift           # Entry point
├── Converter.swift      # Main logic
├── MathConverter.swift  # Math rendering
├── XMLScanner.swift     # XML scanning
├── FileReplacer.swift   # File processing
└── CodeHighlighter.swift
```

## Testing Your Migration

1. **Start with simple files:**
   ```bash
   # Test with basic math
   mathify -i simple.xhtml -o output.xhtml
   ```

2. **Compare outputs:**
   ```bash
   # Node.js version
   node start.js -i test.xhtml -o node-output.xhtml

   # Swift version
   mathify -i test.xhtml -o swift-output.xhtml

   # Compare results
   diff node-output.xhtml swift-output.xhtml
   ```

3. **Gradually increase complexity:**
   - Test with your actual content
   - Check rendering quality
   - Verify all math expressions render correctly

## Extending the Swift Version

If you need features not in the Swift version, you can:

1. **Add LaTeX commands:**
   Edit `Sources/Mathify/MathConverter.swift` and add to conversion functions

2. **Add language support:**
   Edit `Sources/Mathify/CodeHighlighter.swift` and add language handlers

3. **Improve rendering:**
   Enhance HTML/SVG generation in `MathConverter.swift`

## Troubleshooting

### Math Not Rendering Correctly

**Problem:** Complex equations don't render properly
**Solution:** Use the Node.js version for complex math, or extend the Swift implementation

### Performance Issues

**Problem:** Swift version is slow for large files
**Solution:** Increase batch size: `--batch-size 5000`

### Missing Features

**Problem:** Specific LaTeX command not supported
**Solution:** Check supported features list, consider contributing or using Node.js version

## Contributing

We welcome contributions to improve LaTeX support in the Swift version! Areas that need work:

1. Matrix and array support
2. More mathematical operators
3. Advanced formatting commands
4. Better SVG rendering
5. Additional programming language support for highlighting

## Support

For issues specific to:
- **Node.js version:** Check original documentation
- **Swift version:** Open an issue on GitHub with `[Swift]` prefix
- **Migration questions:** Tag issue with `migration`

## Conclusion

The Swift version provides a solid foundation for basic to moderate mathematical content with excellent performance and no runtime dependencies. For advanced mathematical typesetting, the Node.js/MathJax version remains the gold standard.

Choose the version that best fits your needs, or use both in a hybrid approach!
