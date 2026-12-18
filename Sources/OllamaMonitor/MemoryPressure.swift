import Darwin

/// The system memory pressure, as Activity Monitor shows it.
enum MemoryPressure: Equatable {
    case normal
    case warning
    case critical

    /// Maps the kernel's level, which is 1, 2 or 4.
    init(kernelLevel: Int32) {
        switch kernelLevel {
        case 4: self = .critical
        case 2: self = .warning
        default: self = .normal
        }
    }

    static func current() -> Self {
        var level: Int32 = 0
        var size = MemoryLayout<Int32>.size
        sysctlbyname("kern.memorystatus_vm_pressure_level", &level, &size, nil, 0)
        return Self(kernelLevel: level)
    }
}
