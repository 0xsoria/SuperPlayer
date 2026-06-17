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
                    Text("Instructions guide the model's behavior. Takes effect on the next new chat.")
                }

                Section {
                    Picker("Sampling Mode", selection: $settings.samplingMode) {
                        ForEach(ModelSettings.SamplingModeSelection.allCases, id: \.self) { mode in
                            Text(mode.rawValue).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)

                    switch settings.samplingMode {
                    case .greedy:
                        EmptyView()

                    case .randomTop:
                        Stepper(value: $settings.top, in: 1...200) {
                            HStack {
                                Text("Top K")
                                Spacer()
                                Text("\(settings.top)")
                                    .monospacedDigit()
                                    .foregroundStyle(.secondary)
                            }
                        }
                        seedRow

                    case .randomProbabilityThreshold:
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text("Probability Threshold")
                                Spacer()
                                Text(String(format: "%.2f", settings.probabilityThreshold))
                                    .monospacedDigit()
                                    .foregroundStyle(.secondary)
                            }
                            Slider(value: $settings.probabilityThreshold, in: 0.01...1.0, step: 0.01)
                        }
                        seedRow
                    }
                } header: {
                    Text("Sampling Mode")
                } footer: {
                    samplingFooter
                }

                Section {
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
                } header: {
                    Text("Temperature")
                } footer: {
                    Text("Scales the token probability distribution. Lower is more focused; higher is more creative.")
                }

                Section {
                    Toggle("Custom Max Tokens", isOn: $settings.useMaxTokens)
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
                    Text("Maximum tokens the model may produce. Enforcing a hard limit can produce truncated output.")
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
        .frame(minWidth: 440, minHeight: 600)
        #endif
    }

    private var seedRow: some View {
        HStack {
            Toggle("Seed", isOn: $settings.useSeed)
            if settings.useSeed {
                Spacer()
                TextField("0", value: Binding(
                    get: { Int(settings.seed) },
                    set: { settings.seed = UInt64(max(0, $0)) }
                ), format: .number)
                .multilineTextAlignment(.trailing)
                .monospacedDigit()
                #if os(iOS)
                .keyboardType(.numberPad)
                #endif
                .frame(width: 100)
            }
        }
    }

    @ViewBuilder
    private var samplingFooter: some View {
        switch settings.samplingMode {
        case .greedy:
            Text("Always picks the highest-probability token. Fully deterministic.")
        case .randomTop:
            Text("Considers only the top K most likely tokens at each step. Lower K is more focused.")
        case .randomProbabilityThreshold:
            Text("Considers the smallest set of tokens whose cumulative probability meets the threshold (nucleus sampling).")
        }
    }
}
