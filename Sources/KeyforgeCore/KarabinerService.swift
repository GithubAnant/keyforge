import Foundation

public enum KarabinerServiceError: LocalizedError {
    case notInstalled
    case commandFailed(String)

    public var errorDescription: String? {
        switch self {
        case .notInstalled:
            return "Karabiner-Elements CLI was not found."
        case let .commandFailed(message):
            return message
        }
    }
}

public struct KarabinerService {
    public static let defaultCLIPath = "/Library/Application Support/org.pqrs/Karabiner-Elements/bin/karabiner_cli"

    public var cliPath: String

    public init(cliPath: String = Self.defaultCLIPath) {
        self.cliPath = cliPath
    }

    public var isInstalled: Bool {
        FileManager.default.isExecutableFile(atPath: cliPath)
    }

    public func version() -> String? {
        guard isInstalled else {
            return nil
        }

        guard let result = try? ProcessRunner.run(cliPath, arguments: ["--version"]),
              result.status == 0 else {
            return nil
        }

        return result.standardOutput.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    public func connectedDevices() throws -> [DeviceIdentifier] {
        guard isInstalled else {
            throw KarabinerServiceError.notInstalled
        }

        let result = try ProcessRunner.run(cliPath, arguments: ["--list-connected-devices"])
        guard result.status == 0 else {
            throw KarabinerServiceError.commandFailed(result.combinedOutput)
        }

        return ConnectedDeviceParser.parse(result.standardOutput)
            .filter(\.isKeyboard)
    }

    public func lintComplexModifications(at path: String) throws -> ProcessResult? {
        guard isInstalled else {
            return nil
        }

        return try ProcessRunner.run(cliPath, arguments: ["--lint-complex-modifications", path])
    }
}
