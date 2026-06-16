import Foundation

struct ModelSettings: Sendable {
    var systemInstructions: String = "You are a helpful assistant."
    var temperature: Double = 0.7
    var maximumResponseTokens: Int = 1024
    var useTemperature: Bool = false
    var useMaxTokens: Bool = false
}
