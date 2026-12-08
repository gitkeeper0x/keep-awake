import AppKit
import KeepAwakeCore
import SwiftUI

struct MenuBarContent: View {
    @ObservedObject var keeper: AwakeKeeper

    var body: some View {
        Text(keeper.statusText)

        if let error = keeper.errorMessage {
            Text(error)
                .foregroundStyle(.red)
        }

        Divider()

        if keeper.isActive {
            Button("Turn Off") {
                keeper.deactivate()
            }
            .keyboardShortcut(".", modifiers: [.command])
        }

        Menu("Keep Awake") {
            ForEach(keeper.presets) { duration in
                Button {
                    keeper.activate(duration)
                } label: {
                    if keeper.isActive, keeper.activeDuration == duration {
                        Label(duration.title, systemImage: "checkmark")
                    } else {
                        Text(duration.title)
                    }
                }
            }
        }

        Divider()

        Button {
            keeper.setOpenAtLogin(!keeper.isOpenAtLoginEnabled)
        } label: {
            if keeper.isOpenAtLoginEnabled {
                Label("Open at Login", systemImage: "checkmark")
            } else {
                Text("Open at Login")
            }
        }

        Button {
            keeper.setStayAwakeOnSystemWake(!keeper.stayAwakeOnSystemWake)
        } label: {
            if keeper.stayAwakeOnSystemWake {
                Label("Stay Awake After Wake (30m)", systemImage: "checkmark")
            } else {
                Text("Stay Awake After Wake (30m)")
            }
        }

        Divider()

        Button("Quit KeepAwake") {
            keeper.deactivate()
            NSApplication.shared.terminate(nil)
        }
        .keyboardShortcut("q", modifiers: [.command])
    }
}
