import SwiftUI

@main
struct OllamaMonitorApp: App {
    @State private var monitor = Monitor()

    var body: some Scene {
        MenuBarExtra {
            MenuBarContent(monitor: monitor)
        } label: {
            let isLoaded = !monitor.status.models.isEmpty
            Image(systemName: isLoaded ? "memorychip.fill" : "memorychip")
                .accessibilityLabel(isLoaded ? "Ollama: model loaded" : "Ollama: no model loaded")
        }
    }
}
