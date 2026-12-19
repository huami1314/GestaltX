//
//  GestaltXApp.swift
//  GestaltX
//

import SwiftUI

@main
struct GestaltXApp: App {
    init() {
        // Register the continued-processing launch handler early. It is only
        // ever *submitted* later, from an explicit pairing/capture action.
        DeviceConsoleBackgroundTask.shared.registerIfNeeded()
        // A reinstall can move the app's data container while the pairing
        // index keeps its old absolute path. Resolve it once at launch so
        // capture never opens a stale path.
        Task {
            let store = DevicePairingStore(directory: DeviceConsolePaths.pairing,
                                           device: DeviceConsolePaths.deviceIdentifier)
            _ = await store.currentPairingPath()
        }
    }

    /// Locales the interface lays out right to left. Persian and Arabic are the
    /// right-to-left languages GestaltX ships; everything else stays left to right.
    private static let rightToLeftLanguages = ["fa", "ar"]

    private static var interfaceLayoutDirection: LayoutDirection {
        guard let language = Bundle.main.preferredLocalizations.first else { return .leftToRight }
        return rightToLeftLanguages.contains { language.hasPrefix($0) } ? .rightToLeft : .leftToRight
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.layoutDirection, Self.interfaceLayoutDirection)
        }
    }
}
