import Foundation

public struct KarabinerConfigWriteResult: Equatable {
    public var configURL: URL
    public var backupURL: URL?
    public var keyforgeRuleCount: Int
}

public final class KarabinerConfigStore {
    public static let defaultConfigURL = FileManager.default
        .homeDirectoryForCurrentUser
        .appendingPathComponent(".config/karabiner/karabiner.json")

    private let configURL: URL
    private let fileManager: FileManager

    public init(
        configURL: URL = KarabinerConfigStore.defaultConfigURL,
        fileManager: FileManager = .default
    ) {
        self.configURL = configURL
        self.fileManager = fileManager
    }

    public func install(rule: [String: Any]) throws -> KarabinerConfigWriteResult {
        let root = try loadRoot()
        let edited = try KarabinerConfigEditor.installing(rule: rule, into: root)
        let backupURL = try write(edited)
        return KarabinerConfigWriteResult(
            configURL: configURL,
            backupURL: backupURL,
            keyforgeRuleCount: KarabinerConfigEditor.keyforgeRuleCount(in: edited)
        )
    }

    public func removeKeyforgeRules() throws -> KarabinerConfigWriteResult {
        let root = try loadRoot()
        let edited = try KarabinerConfigEditor.removingKeyforgeRules(from: root)
        let backupURL = try write(edited)
        return KarabinerConfigWriteResult(
            configURL: configURL,
            backupURL: backupURL,
            keyforgeRuleCount: KarabinerConfigEditor.keyforgeRuleCount(in: edited)
        )
    }

    public func loadRoot() throws -> [String: Any] {
        guard fileManager.fileExists(atPath: configURL.path) else {
            return KarabinerConfigEditor.defaultConfig()
        }

        let data = try Data(contentsOf: configURL)
        guard let root = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw KarabinerConfigEditorError.invalidRoot
        }
        return root
    }

    private func write(_ root: [String: Any]) throws -> URL? {
        try fileManager.createDirectory(
            at: configURL.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )

        let backupURL = try backupExistingConfigIfNeeded()
        let data = try JSONSerialization.data(
            withJSONObject: root,
            options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        )
        try data.write(to: configURL, options: .atomic)

        return backupURL
    }

    private func backupExistingConfigIfNeeded() throws -> URL? {
        guard fileManager.fileExists(atPath: configURL.path) else {
            return nil
        }

        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyyMMdd-HHmmss"

        let backupURL = configURL.deletingLastPathComponent()
            .appendingPathComponent("karabiner.json.keyforge-backup-\(formatter.string(from: Date()))")

        try fileManager.copyItem(at: configURL, to: backupURL)
        return backupURL
    }
}
