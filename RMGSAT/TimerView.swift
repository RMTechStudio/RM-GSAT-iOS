import SwiftUI

struct TimerPreset: Identifiable {
    let name: String; let minutes: Int; let subject: Subject?
    var id: String { name }
}

struct TimerView: View {
    @State private var active: TimerPreset?
    let presets = [
        TimerPreset(name: "數A", minutes: 100, subject: .mathA),
        TimerPreset(name: "自然", minutes: 110, subject: .natural),
        TimerPreset(name: "英文", minutes: 100, subject: .english),
        TimerPreset(name: "國綜", minutes: 80, subject: .chinese),
        TimerPreset(name: "數學小練", minutes: 25, subject: nil),
    ]
    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text("主要計時用 YPT 鎖 app；這裡是備用。開始後全螢幕顯示，手機放包包。")
                        .font(.footnote).foregroundStyle(.secondary)
                }
                Section("備用計時") {
                    ForEach(presets) { p in
                        Button { active = p } label: {
                            HStack {
                                Text(p.name).foregroundStyle(.primary)
                                Spacer()
                                Text("\(p.minutes) 分鐘").foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
            .navigationTitle("計時")
            .fullScreenCover(item: $active) { p in CountdownView(preset: p) }
        }
    }
}

struct CountdownView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var store: Store
    let preset: TimerPreset
    @State private var remaining: Int
    @State private var running = true
    @State private var confirmStop = false
    @State private var finished = false
    @State private var showingScore = false
    let ticker = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    init(preset: TimerPreset) {
        self.preset = preset
        _remaining = State(initialValue: preset.minutes * 60)
    }
    var body: some View {
        ZStack {
            Color(.systemBackground).ignoresSafeArea()
            VStack(spacing: 32) {
                Text(preset.name).font(.headline).foregroundStyle(.secondary)
                Text(timeText)
                    .font(.system(size: 84, weight: .bold, design: .rounded))
                    .monospacedDigit()
                if finished {
                    Text("時間到，停筆訂正。").foregroundStyle(.secondary)
                    if preset.subject != nil {
                        Button("填分數") { showingScore = true }
                            .buttonStyle(.borderedProminent)
                    }
                    Button("完成") { dismiss() }
                } else {
                    HStack(spacing: 16) {
                        Button(running ? "暫停" : "繼續") { running.toggle() }
                            .buttonStyle(.bordered)
                        Button("提前結束", role: .destructive) { confirmStop = true }
                            .buttonStyle(.bordered)
                    }
                }
            }
            .padding(24)
        }
        .onReceive(ticker) { _ in
            guard running, !finished else { return }
            if remaining > 0 { remaining -= 1 }
            if remaining == 0 { finished = true; running = false }
        }
        .confirmationDialog("確定提前結束？", isPresented: $confirmStop) {
            Button("結束計時", role: .destructive) { dismiss() }
            Button("繼續寫", role: .cancel) {}
        }
        .sheet(isPresented: $showingScore, onDismiss: { dismiss() }) { AddScoreView() }
    }
    var timeText: String {
        String(format: "%d:%02d:%02d", remaining / 3600, (remaining % 3600) / 60, remaining % 60)
    }
}
