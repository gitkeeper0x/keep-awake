import SwiftUI

@main
struct KeepAwakeApp: App {
    @StateObject private var keeper = AwakeKeeper()

    var body: some Scene {
        MenuBarExtra {
            MenuBarContent(keeper: keeper)
        } label: {
            if keeper.isActive {
                Image("MenuBarIcon")
                    .renderingMode(.template)
                    .accessibilityLabel("KeepAwake on")
            } else {
                Image("MenuBarIcon")
                    .renderingMode(.template)
                    .opacity(0.55)
                    .accessibilityLabel("KeepAwake off")
            }
        }
        .menuBarExtraStyle(.menu)
    }
}
