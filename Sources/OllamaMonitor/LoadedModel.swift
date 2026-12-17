import Foundation

struct LoadedModel: Equatable, Identifiable {
    let name: String
    let size: Int64
    let gpuShare: Double
    let contextLength: Int
    let unloadTime: UnloadTime

    var id: String { name }
}

enum UnloadTime: Equatable {
    case at(Date)
    case whenIdle
    case never

    init(expiresAt: Date, now: Date) {
        if expiresAt.timeIntervalSince(now) > 10 * 365 * 86_400 {
            // Ollama turns a negative keep-alive into an expiry centuries away.
            self = .never
        } else if expiresAt <= now {
            // The expiry is only renewed when a request finishes, so it can pass during a long one.
            self = .whenIdle
        } else {
            self = .at(expiresAt)
        }
    }
}

/// The response from Ollama's `/api/ps`.
struct RunningModelsResponse: Decodable {
    struct Model: Decodable {
        let name: String
        let size: Int64
        let sizeVram: Int64
        let contextLength: Int
        let expiresAt: Date
    }

    let models: [Model]

    static func decode(_ data: Data) throws -> Self {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        decoder.dateDecodingStrategy = .custom { decoder in
            // Ollama sends a varying number of fractional digits, which .iso8601 rejects.
            let text = try decoder.singleValueContainer().decode(String.self)
                .replacing(/\.\d+/, with: "")
            return try Date(text, strategy: .iso8601)
        }
        return try decoder.decode(Self.self, from: data)
    }

    func loadedModels(now: Date) -> [LoadedModel] {
        models.map { model in
            LoadedModel(
                name: model.name,
                size: model.size,
                gpuShare: model.size > 0 ? Double(model.sizeVram) / Double(model.size) : 0,
                contextLength: model.contextLength,
                unloadTime: UnloadTime(expiresAt: model.expiresAt, now: now)
            )
        }
    }
}
