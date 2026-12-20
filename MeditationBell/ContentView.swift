import SwiftUI

struct ContentView: View {
    @StateObject private var engine = SessionEngine()

    @AppStorage("durationMinutes") private var durationMinutes = 20
    @AppStorage("intervalMinutes") private var intervalMinutes = 5
    @AppStorage("sound") private var soundRaw = BellSound.temple.rawValue
    @AppStorage("volume") private var volume = 0.8
    @AppStorage("vibrate") private var vibrate = false
    @AppStorage("startBell") private var startBell = true
    @AppStorage("endBell") private var endBell = true
    @AppStorage("keepScreenAwake") private var keepScreenAwake = false

    private var sound: BellSound { BellSound(rawValue: soundRaw) ?? .temple }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(spacing: 8) {
                        Text(timeString(engine.isRunning ? engine.remainingSeconds
                                                           : durationMinutes * 60))
                            .font(.system(size: 64, weight: .light, design: .rounded))
                            .monospacedDigit()
                        Text(engine.isRunning ? "remaining" : "session length")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Button(engine.isRunning ? "End Session" : "Begin") {
                            toggleSession()
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                        .tint(engine.isRunning ? .red : .accentColor)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                }

                Section("Session") {
                    Stepper("Duration: \(durationMinutes) min",
                            value: $durationMinutes, in: 1...180)
                    Stepper(intervalMinutes == 0
                                ? "Interval bell: off"
                                : "Interval bell: every \(intervalMinutes) min",
                            value: $intervalMinutes, in: 0...60)
                    Toggle("Start bell", isOn: $startBell)
                    Toggle("End bell", isOn: $endBell)
                }
                .disabled(engine.isRunning)

                Section("Bell") {
                    Picker("Sound", selection: $soundRaw) {
                        ForEach(BellSound.allCases) { s in
                            Text(s.displayName).tag(s.rawValue)
                        }
                    }
                    HStack {
                        Image(systemName: "speaker.fill")
                        Slider(value: $volume, in: 0...1)
                        Image(systemName: "speaker.wave.3.fill")
                    }
                    Button("Preview bell") {
                        BellPlayer.shared.volume = Float(volume)
                        BellPlayer.shared.ring(sound, vibrate: vibrate)
                    }
                    Toggle("Vibrate with bell", isOn: $vibrate)
                    Toggle("Keep screen awake", isOn: $keepScreenAwake)
                }

                Section {
                    Text("No ads. No subscription. Works offline. "
                         + "Bells ring even with the screen locked.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Meditation Bell")
        }
    }

    private func toggleSession() {
        if engine.isRunning {
            engine.stop(ringEndBell: false)
        } else {
            engine.start(settings: SessionEngine.Settings(
                durationMinutes: durationMinutes,
                intervalMinutes: intervalMinutes,
                sound: sound,
                volume: Float(volume),
                vibrate: vibrate,
                startBell: startBell,
                endBell: endBell,
                keepScreenAwake: keepScreenAwake))
        }
    }

    private func timeString(_ seconds: Int) -> String {
        let h = seconds / 3600
        let m = (seconds % 3600) / 60
        let s = seconds % 60
        if h > 0 {
            return String(format: "%d:%02d:%02d", h, m, s)
        }
        return String(format: "%02d:%02d", m, s)
    }
}

#Preview {
    ContentView()
}
