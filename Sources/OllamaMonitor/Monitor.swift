import Observation

enum Status: Equatable {
    case notRunning
    case running([LoadedModel])

    var models: [LoadedModel] {
        if case .running(let models) = self { models } else { [] }
    }
}

@MainActor @Observable
final class Monitor {
    private(set) var status = Status.notRunning
    private(set) var memoryPressure = MemoryPressure.normal
    private let client = OllamaClient()

    init() {
        Task {
            while true {
                await refresh()
                try? await Task.sleep(for: .seconds(2), tolerance: .seconds(1))
            }
        }
    }

    func unload(_ model: LoadedModel) async {
        try? await client.unload(model)
        await refresh()
    }

    private func refresh() async {
        let latest = (try? await client.loadedModels()).map(Status.running) ?? .notRunning
        // Assigning an unchanged value would still redraw the menu bar.
        if latest != status { status = latest }
        let pressure = MemoryPressure.current()
        if pressure != memoryPressure { memoryPressure = pressure }
    }
}
