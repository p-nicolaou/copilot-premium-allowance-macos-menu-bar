import SwiftUI

@main
struct CopilotWidgetApp: App {
    @StateObject private var manager = CopilotManager()

    var body: some Scene {
        MenuBarExtra {
            if !manager.isConfigured {
                Text("Setup required")
                    .font(.caption)
                    .foregroundColor(.secondary)
            } else if let data = manager.data {
                Text("Usage: \(data.percentageInt)%")
                Text("\(data.totalRequests) / \(data.totalRequestsLimit) requests")

                if let lastRefreshed = manager.lastRefreshed {
                    Text("Updated: \(lastRefreshed, style: .relative) ago")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            } else if manager.isLoading {
                Text("Loading...")
            } else if let error = manager.errorMessage {
                Text(error)
                    .font(.caption)
                    .foregroundColor(.red)
            }

            Divider()

            Button("Refresh Now") {
                Task { await manager.fetchData() }
            }
            .keyboardShortcut("r")
            .disabled(!manager.isConfigured)

            Button("Settings...") {
                SettingsWindowController.shared.show(manager: manager)
            }
            .keyboardShortcut(",")

            Divider()

            Button("Quit") {
                NSApplication.shared.terminate(nil)
            }
            .keyboardShortcut("q")

        } label: {
            if let data = manager.data {
                Text("\(data.percentageInt)%")
                    .monospacedDigit()
                    .foregroundColor(manager.statusColor)
            } else if manager.isLoading {
                Text("...")
            } else {
                Text("--%")
            }
        }
        .menuBarExtraStyle(.menu)
    }
}

// MARK: - Settings Window Controller

@MainActor
final class SettingsWindowController {
    static let shared = SettingsWindowController()
    private var window: NSWindow?

    func show(manager: CopilotManager) {
        if let existing = window, existing.isVisible {
            existing.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }

        let settingsView = SettingsView()
            .environmentObject(manager)

        let hostingController = NSHostingController(rootView: settingsView)
        let newWindow = NSWindow(contentViewController: hostingController)
        newWindow.title = "Copilot Widget Settings"
        newWindow.styleMask = [.titled, .closable]
        newWindow.center()
        newWindow.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)

        self.window = newWindow
    }
}
