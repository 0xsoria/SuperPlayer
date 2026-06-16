import SwiftUI

struct ModelSettingsView: View {
    @Binding var settings: ModelSettings
    let onApply: () -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Label("System Instructions", systemImage: "text.bubble")
                            .font(.headline)
                        TextEditor(text: $settings.systemInstructions)
                            .frame(minHeight: 100)
                            .font(.body)
                    }
                } footer: {
                    Text("Instructions guide the model's behavior throughout the conversation. Takes effect on the next new chat.")
                }

                Section {
                    Picker("Mode", selection: $settings.samplingMode) {
                        ForEach(ModelSettings.SamplingModeSelection.allCases, id: \.self) { mode in
                            Text(mode.rawValue).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)

                    if settings.samplingMode == .random {
                        Toggle("Custom Temperature", isOn: $settings.useTemperature)
                        if settings.useTemperature {
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text("Temperature")
                                    Spacer()
                                    Text(String(format: "%.2f", settings.temperature))
                                        .monospacedDigit()
                                        .foregroundStyle(.secondary)
                                }
                                Slider(value: $settings.temperature, in: 0.0...2.0, step: 0.01)
                            }
                        }

                        Toggle("Custom Seed", isOn: $settings.useSeed)
                        if settings.useSeed {
                            HStack {
                                Text("Seed")
                                Spacer()
                                TextField("0", value: $settings.seed, format: .number)
                                    .multilineTextAlignment(.trailing)
                                    .monospacedDigit()
                                    #if os(iOS)
                                    .keyboardType(.numberPad)
                                    #endif
                                    .frame(width: 100)
                            }
                        }
                    }
                } header: {
                    Text("Sampling Mode")
                } footer: {
                    samplingFooter
                }

                Section {
                    Toggle("Custom Token Limit", isOn: $settings.useMaxTokens)
                    if settings.useMaxTokens {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text("Max Tokens")
                                Spacer()
                                Text("\(settings.maximumResponseTokens)")
                                    .monospacedDigit()
                                    .foregroundStyle(.secondary)
                            }
                            Slider(
                                value: Binding(
                                    get: { Double(settings.maximumResponseTokens) },
                                    set: { settings.maximumResponseTokens = Int($0) }
                                ),
                                in: 64...4096,
                                step: 64
                            )
                        }
                    }
                } header: {
                    Text("Response Length")
                } footer: {
                    Text("Maximum number of tokens the model will generate in a single response.")
                }

                Section {
                    Button("Reset to Defaults") {
                        settings = ModelSettings()
                    }
                    .foregroundStyle(.orange)
                }
            }
            .navigationTitle("Model Settings")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Apply") { onApply() }
                }
            }
        }
        #if os(macOS)
        .frame(minWidth: 420, minHeight: 560)
        #endif
    }

    @ViewBuilder
    private var samplingFooter: some View {
        switch settings.samplingMode {
        case .greedy:
            Text("Greedy always picks the highest-probability token. Responses are fully deterministic.")
        case .random:
            Text("Random sampling picks tokens proportionally to their probability. Temperature scales the distribution — lower is more focused, higher is more creative. Seed makes results reproducible.")
        }
    }
}
