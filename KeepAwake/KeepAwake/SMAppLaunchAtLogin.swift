import Foundation
import KeepAwakeCore
import ServiceManagement

/// macOS adapter for Login Items via `SMAppService.mainApp`.
final class SMAppLaunchAtLogin: LaunchAtLoginControlling {
    var isEnabled: Bool {
        SMAppService.mainApp.status == .enabled
    }

    func setEnabled(_ enabled: Bool) throws {
        if enabled {
            try SMAppService.mainApp.register()
        } else {
            try SMAppService.mainApp.unregister()
        }
    }
}
