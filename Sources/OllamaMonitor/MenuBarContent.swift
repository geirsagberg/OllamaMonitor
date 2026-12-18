import SwiftUI

struct MenuBarContent: View {
    let monitor: Monitor

    var body: some View {
        info(memoryPressureText)
        Divider()

        switch monitor.status {
        case .notRunning:
            info("Ollama is not running")
        case .running(let models) where models.isEmpty:
            info("No model loaded")
        case .running(let models):
            ForEach(models) { model in
                Section(model.name) {
                    info("Memory: \(model.size.formatted(.byteCount(style: .file)))")
                    info("On GPU: \(model.gpuShare.formatted(.percent.precision(.fractionLength(0))))")
                    info("Max context: \(model.contextLength.formatted()) tokens")
                    switch model.unloadTime {
                    case .at(let date): info("Unloads at \(date.formatted(.dateTime.hour().minute()))")
                    case .whenIdle: info("Unloads when idle")
                    case .never: info("Stays loaded")
                    }
                    Divider()
                    Button("Unload now") { Task { await monitor.unload(model) } }
                }
            }
        }

        Divider()

        Button("Quit OllamaMonitor") { NSApp.terminate(nil) }
    }

    private var memoryPressureText: String {
        switch monitor.memoryPressure {
        case .normal: "🟢 Memory pressure: normal"
        case .warning: "🟡 Memory pressure: high"
        case .critical: "🔴 Memory pressure: critical"
        }
    }

    /// Menus dim plain text until it is hard to read. A button without an action keeps full contrast.
    private func info(_ text: String) -> some View {
        Button(text) {}
    }
}
