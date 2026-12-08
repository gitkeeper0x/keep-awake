import Foundation

/// External on/off request from URL scheme or CLI.
public enum WakeCommand: Equatable, Sendable {
    case on(AwakeDuration)
    case off
}

public enum WakeRequestParser {
    public static func parse(url: URL) -> WakeCommand? {
        guard let scheme = url.scheme?.lowercased(), scheme == "keepawake" else {
            return nil
        }

        let action = (url.host ?? url.path.trimmingCharacters(in: CharacterSet(charactersIn: "/")))
            .lowercased()

        switch action {
        case "on":
            if let minutes = minutesQuery(from: url) {
                return .on(.minutes(minutes))
            }
            return .on(.indefinite)
        case "off":
            return .off
        default:
            return nil
        }
    }

    public static func parse(arguments: [String]) -> WakeCommand? {
        guard let first = arguments.first?.lowercased() else { return nil }

        switch first {
        case "on":
            if arguments.count == 1 {
                return .on(.indefinite)
            }
            guard arguments.count == 2, let minutes = Int(arguments[1]), minutes > 0 else {
                return nil
            }
            return .on(.minutes(minutes))
        case "off":
            return .off
        default:
            return nil
        }
    }

    /// Distributed-notification payload: `action` = on|off, optional `minutes`.
    public static func parse(action: String?, minutes: String?) -> WakeCommand? {
        switch action?.lowercased() {
        case "on":
            if let minutes, let value = Int(minutes), value > 0 {
                return .on(.minutes(value))
            }
            return .on(.indefinite)
        case "off":
            return .off
        default:
            return nil
        }
    }

    public static let distributedNotificationName = "com.keepawake.command"

    public static func url(for command: WakeCommand) -> URL {
        switch command {
        case .off:
            return URL(string: "keepawake://off")!
        case .on(.indefinite):
            return URL(string: "keepawake://on")!
        case .on(.minutes(let minutes)):
            return URL(string: "keepawake://on?minutes=\(minutes)")!
        }
    }

    private static func minutesQuery(from url: URL) -> Int? {
        guard
            let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems,
            let raw = items.first(where: { $0.name == "minutes" })?.value,
            let minutes = Int(raw),
            minutes > 0
        else {
            return nil
        }
        return minutes
    }
}
