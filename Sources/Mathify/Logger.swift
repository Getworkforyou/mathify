import Foundation

enum LogLevel: Int, Comparable {
    case debug = 0
    case info = 1
    case warn = 2
    case error = 3
    case fatal = 4

    static func < (lhs: LogLevel, rhs: LogLevel) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

struct Logger {
    let level: LogLevel

    init(level: LogLevel = .info) {
        self.level = level
    }

    func debug(_ message: String) {
        log(.debug, message)
    }

    func info(_ message: String) {
        log(.info, message)
    }

    func warn(_ message: String) {
        log(.warn, message)
    }

    func error(_ message: String) {
        log(.error, message)
    }

    func fatal(_ message: String) {
        log(.fatal, message)
    }

    private func log(_ messageLevel: LogLevel, _ message: String) {
        guard messageLevel >= level else { return }

        let timestamp = ISO8601DateFormatter().string(from: Date())
        let levelString: String

        switch messageLevel {
        case .debug: levelString = "DEBUG"
        case .info: levelString = "INFO"
        case .warn: levelString = "WARN"
        case .error: levelString = "ERROR"
        case .fatal: levelString = "FATAL"
        }

        let output = "[\(timestamp)] [\(levelString)] \(message)"

        if messageLevel >= .error {
            fputs(output + "\n", stderr)
        } else {
            print(output)
        }
    }
}
