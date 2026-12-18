import Testing
@testable import OllamaMonitor

struct MemoryPressureTests {
    @Test func `reads the kernel's pressure levels`() {
        #expect(MemoryPressure(kernelLevel: 1) == .normal)
        #expect(MemoryPressure(kernelLevel: 2) == .warning)
        #expect(MemoryPressure(kernelLevel: 4) == .critical)
    }
}
