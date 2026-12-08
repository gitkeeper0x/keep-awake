import Foundation

/// File IPC so CLI tools can talk to the running app without URL schemes
/// or distributed notifications.
public enum WakeCommandFile {
    public static let directoryName = "KeepAwake"
    public static let fileName = "command.json"

    public static func directoryURL(
        fileManager: FileManager = .default
    ) -> URL {
        let base = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSHomeDirectory()).appendingPathComponent("Library/Application Support")
        return base.appendingPathComponent(directoryName, isDirectory: true)
    }

    public static func commandURL(fileManager: FileManager = .default) -> URL {
        directoryURL(fileManager: fileManager).appendingPathComponent(fileName)
    }

    public static func encode(_ command: WakeCommand) throws -> Data {
        var payload: [String: Any] = [:]
        switch command {
        case .off:
            payload["action"] = "off"
        case .on(.indefinite):
            payload["action"] = "on"
        case .on(.minutes(let minutes)):
            payload["action"] = "on"
            payload["minutes"] = minutes
        }
        return try JSONSerialization.data(withJSONObject: payload, options: [.prettyPrinted])
    }

    public static func parse(data: Data) -> WakeCommand? {
        guard
            let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
        else {
            return nil
        }
        let action = object["action"] as? String
        let minutes: String?
        if let value = object["minutes"] as? Int {
            minutes = String(value)
        } else {
            minutes = object["minutes"] as? String
        }
        return WakeRequestParser.parse(action: action, minutes: minutes)
    }

    public static func write(
        _ command: WakeCommand,
        fileManager: FileManager = .default
    ) throws {
        let dir = directoryURL(fileManager: fileManager)
        try fileManager.createDirectory(at: dir, withIntermediateDirectories: true)
        let data = try encode(command)
        try data.write(to: commandURL(fileManager: fileManager), options: .atomic)
    }

    public static func consume(
        fileManager: FileManager = .default
    ) -> WakeCommand? {
        let url = commandURL(fileManager: fileManager)
        guard
            let data = try? Data(contentsOf: url),
            let command = parse(data: data)
        else {
            return nil
        }
        try? fileManager.removeItem(at: url)
        return command
    }
}
