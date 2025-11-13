import Foundation

/// Pipe And Replace Arbitrary Stuff (PARAS)
/// Processes a file line by line, making replacements at specified positions
class FileReplacer {
    struct Replacement {
        let posStart: (line: Int, column: Int)
        let posEnd: (line: Int, column: Int)
        let substitution: String
    }

    static func processFile(
        inputURL: URL,
        outputURL: URL,
        replacements: [Replacement]
    ) throws {
        guard let inputStream = InputStream(url: inputURL) else {
            throw FileReplacerError.cannotOpenInput
        }

        guard let outputStream = OutputStream(url: outputURL, append: false) else {
            throw FileReplacerError.cannotOpenOutput
        }

        inputStream.open()
        outputStream.open()

        defer {
            inputStream.close()
            outputStream.close()
        }

        var sortedReplacements = replacements.sorted { r1, r2 in
            if r1.posStart.line != r2.posStart.line {
                return r1.posStart.line < r2.posStart.line
            }
            return r1.posStart.column < r2.posStart.column
        }

        var lineNumber = 1
        var spillover = ""
        var replaceTo: (line: Int, column: Int)?
        var finished = false

        let bufferSize = 4096
        let buffer = UnsafeMutablePointer<UInt8>.allocate(capacity: bufferSize)
        defer { buffer.deallocate() }

        while inputStream.hasBytesAvailable {
            let bytesRead = inputStream.read(buffer, maxLength: bufferSize)
            guard bytesRead > 0 else { break }

            guard let chunk = String(bytes: UnsafeBufferPointer(start: buffer, count: bytesRead), encoding: .utf8) else {
                throw FileReplacerError.invalidEncoding
            }

            let lines = (spillover + chunk).components(separatedBy: .newlines)

            // Process all complete lines
            for i in 0..<lines.count - 1 {
                let line = lines[i]
                processLine(
                    line: line + "\n",
                    lineNumber: &lineNumber,
                    replacements: &sortedReplacements,
                    replaceTo: &replaceTo,
                    finished: &finished,
                    outputStream: outputStream
                )
                lineNumber += 1
            }

            // Keep the last incomplete line for next iteration
            spillover = lines.last ?? ""
        }

        // Process any remaining spillover
        if !spillover.isEmpty {
            processLine(
                line: spillover,
                lineNumber: &lineNumber,
                replacements: &sortedReplacements,
                replaceTo: &replaceTo,
                finished: &finished,
                outputStream: outputStream
            )
        }
    }

    private static func processLine(
        line: String,
        lineNumber: inout Int,
        replacements: inout [Replacement],
        replaceTo: inout (line: Int, column: Int)?,
        finished: inout Bool,
        outputStream: OutputStream
    ) {
        var lastEndCol = 0

        if finished {
            write(line, to: outputStream)
            return
        }

        // Handle multiline replacements
        if let replaceToPos = replaceTo {
            if lineNumber != replaceToPos.line {
                return
            }
            lastEndCol = replaceToPos.column - 1
            replaceTo = nil

            // If there are no more replacements on this line
            if replacements.isEmpty || replacements[0].posStart.line != lineNumber {
                let remaining = String(line.dropFirst(lastEndCol))
                write(remaining, to: outputStream)
                finished = replacements.isEmpty
                return
            }
        } else if replacements.isEmpty {
            write(line, to: outputStream)
            finished = true
            return
        }

        if !replacements.isEmpty && replacements[0].posStart.line == lineNumber {
            while !replacements.isEmpty && replacements[0].posStart.line == lineNumber {
                let replacement = replacements.removeFirst()

                // Write text before replacement
                let startIdx = line.index(line.startIndex, offsetBy: lastEndCol)
                let endIdx = line.index(line.startIndex, offsetBy: min(replacement.posStart.column - 1, line.count))
                write(String(line[startIdx..<endIdx]), to: outputStream)

                // Write substitution
                write(replacement.substitution, to: outputStream)

                // Check if replacement spans multiple lines
                if replacement.posEnd.line > lineNumber {
                    replaceTo = replacement.posEnd

                    // Remove any replacements that fall within this multiline replacement
                    while !replacements.isEmpty && replacements[0].posStart.line < replacement.posEnd.line {
                        replacements.removeFirst()
                    }
                    return
                }

                lastEndCol = replacement.posEnd.column - 1

                // If no more replacements on this line, write the rest
                if replacements.isEmpty || replacements[0].posStart.line != lineNumber {
                    let startIdx = line.index(line.startIndex, offsetBy: min(lastEndCol, line.count))
                    write(String(line[startIdx...]), to: outputStream)
                    return
                }
            }
        } else {
            write(line, to: outputStream)
        }
    }

    private static func write(_ string: String, to outputStream: OutputStream) {
        guard let data = string.data(using: .utf8) else { return }
        data.withUnsafeBytes { (bytes: UnsafeRawBufferPointer) in
            guard let pointer = bytes.baseAddress?.assumingMemoryBound(to: UInt8.self) else { return }
            outputStream.write(pointer, maxLength: bytes.count)
        }
    }
}

enum FileReplacerError: Error {
    case cannotOpenInput
    case cannotOpenOutput
    case invalidEncoding
}
