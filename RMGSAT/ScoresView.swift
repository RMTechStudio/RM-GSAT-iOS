import SwiftUI
import Charts

struct ScoresView: View {
    @EnvironmentObject var store: Store
    @State private var showingAdd = false
    @State private var filter: Subject = .mathA

    private var rows: [ScoreRecord] {
        store.scores.filter { $0.subject == filter }.sorted { $0.date < $1.date }
    }
    private var sortedDesc: [ScoreRecord] {
        store.scores.sorted { $0.date > $1.date }
    }

    var body: some View {
        NavigationStack {
            List {
                chartSection
                recordsSection
                Section {
                    Text("級分以近年級距約值估算，實際以當年大考中心級距為準。")
                        .font(.caption).foregroundStyle(.secondary)
                }
            }
            .navigationTitle("歷屆分數")
            .toolbar {
                Button { showingAdd = true } label: { Image(systemName: "plus") }
            }
            .sheet(isPresented: $showingAdd) { AddScoreView() }
        }
    }

    private var chartSection: some View {
        Section {
            Picker("科目", selection: $filter) {
                ForEach(Subject.allCases) { Text($0.rawValue).tag($0) }
            }.pickerStyle(.segmented)
            if rows.isEmpty {
                Text("還沒有紀錄，寫完一回就填進來。")
                    .foregroundStyle(.secondary)
            } else {
                ScoreChart(rows: rows, subject: filter)
            }
        }
    }

    private var recordsSection: some View {
        Section("紀錄") {
            ForEach(sortedDesc) { r in
                ScoreRow(record: r)
            }
            .onDelete { idx in
                let sorted = sortedDesc
                idx.forEach { i in store.scores.removeAll { $0.id == sorted[i].id } }
            }
        }
    }
}

private struct ScoreChart: View {
    let rows: [ScoreRecord]
    let subject: Subject
    var body: some View {
        Chart {
            ForEach(rows) { r in
                LineMark(x: .value("日期", r.date),
                         y: .value("估算級分", subject.estimatedLevel(raw: r.rawScore)))
                PointMark(x: .value("日期", r.date),
                          y: .value("估算級分", subject.estimatedLevel(raw: r.rawScore)))
            }
            RuleMark(y: .value("前標", Double(subject.frontBenchmarkLevel)))
                .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                .foregroundStyle(.secondary)
        }
        .chartYScale(domain: 0...15)
        .frame(height: 180)
        .foregroundStyle(.primary)
    }
}

private struct ScoreRow: View {
    let record: ScoreRecord
    private var level: Double { record.subject.estimatedLevel(raw: record.rawScore) }
    private var gap: Double { Double(record.subject.frontBenchmarkLevel) - level }
    private var needRaw: Double {
        max(0, record.subject.rawForLevel(Double(record.subject.frontBenchmarkLevel)) - record.rawScore)
    }
    private var title: String { "\(record.year) \(record.subject.rawValue)" }
    private var scoreText: String {
        String(format: "%d 分・約 %.1f 級", Int(record.rawScore), level)
    }
    private var gapText: String {
        if gap <= 0 { return "已達前標約值" }
        return String(format: "離前標約差 %.1f 級（原始分約再 +%.0f）", gap, needRaw)
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                Text(title).font(.headline)
                Spacer()
                Text(scoreText)
            }
            Text(gapText).font(.caption).foregroundStyle(.secondary)
            if !record.note.isEmpty {
                Text(record.note).font(.caption).foregroundStyle(.secondary)
            }
        }
    }
}

struct AddScoreView: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) var dismiss
    @State private var year = 115
    @State private var subject: Subject = .mathA
    @State private var rawText = ""
    @State private var note = ""
    var body: some View {
        NavigationStack {
            Form {
                Picker("年份", selection: $year) {
                    ForEach([111,112,113,114,115], id: \.self) { Text("\($0) 年").tag($0) }
                }
                Picker("科目", selection: $subject) {
                    ForEach(Subject.allCases) { Text($0.rawValue).tag($0) }
                }
                HStack {
                    Text("原始分數")
                    Spacer()
                    TextField("0", text: $rawText)
                        .keyboardType(.decimalPad).multilineTextAlignment(.trailing)
                    Text("／\(Int(subject.fullScore))").foregroundStyle(.secondary)
                }
                TextField("錯題備註（題號、粗／不／時）", text: $note, axis: .vertical)
            }
            .navigationTitle("新增分數")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("儲存") {
                        if let raw = Double(rawText) {
                            store.scores.append(ScoreRecord(year: year, subject: subject,
                                                            rawScore: raw, note: note))
                        }
                        dismiss()
                    }.disabled(Double(rawText) == nil)
                }
            }
        }
    }
}
