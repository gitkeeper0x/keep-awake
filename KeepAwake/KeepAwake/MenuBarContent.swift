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

        if !keeper.isOpenAtLoginEnabled {
            Divider()

            Button("Open at Login") {
                keeper.setOpenAtLogin(true)
            }
        }

        Divider()

        if MenuChrome(sessionIsActive: keeper.isActive, dockIconVisible: keeper.isDockIconVisible).showsDockRestore {
            Button("Show Icon") {
                keeper.showDockIcon()
            }
        }

        Button("Quit KeepAwake") {
            keeper.deactivate()
            NSApplication.shared.terminate(nil)
        }
        .keyboardShortcut("q", modifiers: [.command])
    }
}
