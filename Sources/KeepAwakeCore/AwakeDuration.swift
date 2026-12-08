import Foundation

/// Supported keep-awake durations from the product spec.
public enum AwakeDuration: Equatable, Identifiable, Sendable {
    case indefinite
    case minutes(Int)

    public var id: String {
        switch self {
        case .indefinite: return "indefinite"
        case .minutes(let value): return "minutes-\(value)"
        }
    }

    public var title: String {
        switch self {
        case .indefinite:
            return "Until turned off"
        case .minutes(let value) where value < 60:
            return "\(value) minutes"
        case .minutes(let value):
            let hours = value / 60
            return hours == 1 ? "1 hour" : "\(hours) hours"
        }
    }

    public var timeInterval: TimeInterval? {
        switch self {
        case .indefinite: return nil
        case .minutes(let value): return TimeInterval(value * 60)
        }
    }

    public static let presets: [AwakeDuration] = [
        .indefinite,
        .minutes(15),
        .minutes(30),
        .minutes(60),
        .minutes(120),
        .minutes(240),
    ]
}
