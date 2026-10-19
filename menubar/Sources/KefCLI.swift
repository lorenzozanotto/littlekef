import Foundation

/// Bridges to the `kef` CLI binary for all speaker operations.
struct KefCLI {
    /// Path to the kef binary. Checks /usr/local/bin first (symlink),
    /// then falls back to the sibling binary in the project.
    static let binaryPath: String = {
        let candidates = [
            "/usr/local/bin/kef",
            Bundle.main.bundleURL
                .deletingLastPathComponent()
                .appendingPathComponent("kef").path
        ]
        for path in candidates {
            if FileManager.default.isExecutableFile(atPath: path) {
                return path
            }
        }
        return "/usr/local/bin/kef"
    }()

    // MARK: - Volume

    static func getVolume() async throws -> Int {
        let output = try await run("volume", "get")
        // Output: "Volume: 40%\n[####...]"
        guard let line = output.components(separatedBy: "\n").first,
              let match = line.range(of: #"\d+"#, options: .regularExpression) else {
            throw KefError.parseError("Cannot parse volume from: \(output)")
        }
        guard let vol = Int(line[match]) else {
            throw KefError.parseError("Invalid volume number")
        }
        return vol
    }

    static func setVolume(_ level: Int) async throws {
        _ = try await run("volume", "set", "\(level)")
    }

    static func volumeUp(_ step: Int = 1) async throws -> Int {
        let output = try await run("volume", "up", "\(step)")
        return parseArrowVolume(output) ?? -1
    }

    static func volumeDown(_ step: Int = 1) async throws -> Int {
        let output = try await run("volume", "down", "\(step)")
        return parseArrowVolume(output) ?? -1
    }

    // MARK: - Playback

    static func togglePlayPause() async throws {
        _ = try await run("play", "toggle")
    }

    static func nextTrack() async throws {
        _ = try await run("play", "next")
    }

    static func previousTrack() async throws {
        _ = try await run("play", "previous")
    }

    // MARK: - Info

    static func getDeviceName() async throws -> String {
        let output = try await run("info")
        for line in output.components(separatedBy: "\n") {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix("Device:") {
                return trimmed.replacingOccurrences(of: "Device:", with: "").trimmingCharacters(in: .whitespaces)
            }
        }
        return "KEF Speaker"
    }

    // MARK: - Source

    static func getSource() async throws -> String {
        let output = try await run("source", "get")
        // "Source: wifi"
        return output.replacingOccurrences(of: "Source: ", with: "").trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func setSource(_ source: String) async throws {
        _ = try await run("source", "set", source)
    }

    // MARK: - Status

    static func getStatus() async throws -> SpeakerStatus {
        let output = try await run("status")
        var status = SpeakerStatus()
        for line in output.components(separatedBy: "\n") {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix("Power:") {
                status.power = trimmed.replacingOccurrences(of: "Power:", with: "").trimmingCharacters(in: .whitespaces)
            } else if trimmed.hasPrefix("Source:") {
                status.source = trimmed.replacingOccurrences(of: "Source:", with: "").trimmingCharacters(in: .whitespaces)
            } else if trimmed.hasPrefix("Volume:") {
                if let match = trimmed.range(of: #"\d+"#, options: .regularExpression) {
                    status.volume = Int(trimmed[match]) ?? 0
                }
            } else if trimmed.hasPrefix("Playing:") {
                status.playing = trimmed.contains("yes")
            } else if trimmed.hasPrefix("Title:") {
                status.title = trimmed.replacingOccurrences(of: "Title:", with: "").trimmingCharacters(in: .whitespaces)
            }
        }
        return status
    }

    // MARK: - Power

    static func powerOff() async throws {
        _ = try await run("power", "off")
    }

    static func powerOn() async throws {
        _ = try await run("power", "on")
    }

    // MARK: - Helpers

    private static func run(_ args: String...) async throws -> String {
        try await withCheckedThrowingContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                let process = Process()
                let pipe = Pipe()
                process.executableURL = URL(fileURLWithPath: binaryPath)
                process.arguments = Array(args)
                process.standardOutput = pipe
                process.standardError = pipe

                do {
                    try process.run()
                    process.waitUntilExit()

                    let data = pipe.fileHandleForReading.readDataToEndOfFile()
                    let output = String(data: data, encoding: .utf8) ?? ""

                    if process.terminationStatus != 0 {
                        continuation.resume(throwing: KefError.commandFailed(output.trimmingCharacters(in: .whitespacesAndNewlines)))
                    } else {
                        continuation.resume(returning: output)
                    }
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    /// Parses "Volume: 30% -> 25%" to extract the final number.
    private static func parseArrowVolume(_ output: String) -> Int? {
        guard let line = output.components(separatedBy: "\n").first else { return nil }
        if let arrowRange = line.range(of: "-> ") {
            let after = line[arrowRange.upperBound...]
            let digits = after.prefix(while: { $0.isNumber })
            return Int(digits)
        }
        if let match = line.range(of: #"\d+"#, options: .regularExpression) {
            return Int(line[match])
        }
        return nil
    }
}

struct SpeakerStatus {
    var power: String = "unknown"
    var source: String = "unknown"
    var volume: Int = 0
    var playing: Bool = false
    var title: String = ""
}

enum KefError: LocalizedError {
    case parseError(String)
    case commandFailed(String)

    var errorDescription: String? {
        switch self {
        case .parseError(let msg): return msg
        case .commandFailed(let msg): return msg
        }
    }
}
