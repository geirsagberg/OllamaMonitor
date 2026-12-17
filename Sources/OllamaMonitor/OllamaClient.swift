import Foundation

struct OllamaClient {
    private let baseURL = URL(string: "http://127.0.0.1:11434/api")!
    private let session: URLSession = {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.timeoutIntervalForRequest = 5
        return URLSession(configuration: configuration)
    }()

    func loadedModels() async throws -> [LoadedModel] {
        let (data, _) = try await session.data(from: baseURL.appending(path: "ps"))
        return try RunningModelsResponse.decode(data).loadedModels(now: .now)
    }

    /// Ollama unloads a model when it gets a request with no prompt and a keep-alive of 0.
    func unload(_ model: LoadedModel) async throws {
        struct Body: Encodable {
            let model: String
            let keep_alive = 0
        }
        var request = URLRequest(url: baseURL.appending(path: "generate"))
        request.httpMethod = "POST"
        request.httpBody = try JSONEncoder().encode(Body(model: model.name))
        _ = try await session.data(for: request)
    }
}
