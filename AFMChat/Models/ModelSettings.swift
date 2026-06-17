import Foundation

struct ModelSettings: Sendable {
    var systemInstructions: String = "You are a helpful assistant."

    // Sampling mode
    var samplingMode: SamplingModeSelection = .randomTop
    var top: Int = 40
    var probabilityThreshold: Double = 0.9
    var useSeed: Bool = false
    var seed: UInt64 = 0

    // Temperature (independent of sampling mode)
    var useTemperature: Bool = false
    var temperature: Double = 1.0

    // Response length
    var useMaxTokens: Bool = false
    var maximumResponseTokens: Int = 1024

    enum SamplingModeSelection: String, CaseIterable, Sendable {
        case greedy = "Greedy"
        case randomTop = "Top K"
        case randomProbabilityThreshold = "Threshold"
    }
}
