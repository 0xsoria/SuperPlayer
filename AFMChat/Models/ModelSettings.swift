import Foundation

struct ModelSettings: Sendable {
    var systemInstructions: String = "You are a helpful assistant."

    // Sampling
    var samplingMode: SamplingModeSelection = .random
    var temperature: Double = 0.7
    var useTemperature: Bool = false
    var seed: Int = 0
    var useSeed: Bool = false

    // Response length
    var maximumResponseTokens: Int = 1024
    var useMaxTokens: Bool = false

    enum SamplingModeSelection: String, CaseIterable, Sendable {
        case greedy = "Greedy"
        case random = "Random"
    }
}
