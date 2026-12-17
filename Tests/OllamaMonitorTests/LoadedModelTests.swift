import Foundation
import Testing
@testable import OllamaMonitor

struct LoadedModelTests {
    let now = Date(timeIntervalSince1970: 1_800_000_000)

    @Test func `reads a loaded model from Ollama's response`() throws {
        let json = """
            {"models":[{"name":"qwen4:35b","size":24695117188,"size_vram":24695117188,
            "context_length":262144,"expires_at":"2027-01-15T09:10:00.29272+01:00"}]}
            """

        let models = try RunningModelsResponse.decode(Data(json.utf8)).loadedModels(now: now)

        #expect(models == [
            LoadedModel(
                name: "qwen4:35b",
                size: 24_695_117_188,
                gpuShare: 1,
                contextLength: 262_144,
                unloadTime: .at(now.addingTimeInterval(600))
            )
        ])
    }

    @Test func `unloads when idle if the expiry passed during a request`() {
        #expect(UnloadTime(expiresAt: now.addingTimeInterval(-1), now: now) == .whenIdle)
    }

    @Test func `never unloads with a negative keep-alive`() {
        #expect(UnloadTime(expiresAt: .distantFuture, now: now) == .never)
    }
}
