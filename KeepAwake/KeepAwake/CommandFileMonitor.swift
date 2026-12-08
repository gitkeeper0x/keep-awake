import Foundation
import KeepAwakeCore

/// Polls Application Support for `command.json` written by `keepawake-ctl`.
@MainActor
final class CommandFileMonitor {
    private var timer: Timer?
    private let onCommand: (WakeCommand) -> Void

    init(onCommand: @escaping (WakeCommand) -> Void) {
        self.onCommand = onCommand
    }

    func start() {
        stop()
        // Pick up a command left before launch.
        poll()
        timer = Timer.scheduledTimer(withTimeInterval: 0.4, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.poll()
            }
        }
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }

    /// Call after system wake so a pending command is applied immediately.
    func pollNow() {
        poll()
    }

    private func poll() {
        guard let command = WakeCommandFile.consume() else { return }
        onCommand(command)
    }
}
