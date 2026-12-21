import SwiftUI
import Charts

struct ScoresView: View {
    @EnvironmentObject var store: Store
    @State private var showingAdd = false
    @State private var filter: Subject = .mathA
    private    var    rows:    [ScoreRecord]    {
                store.scores.filter    {    $0.subject    ==    filter    }.sorted    {    $0.date    <    $1.date    }
    }
    

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Picker("科目", selection: $filter) {
                        ForEach(Subject.allCases) { Text($0.rawValue).tag($0) }
                    }.pickerStyle(.segmented)
                   if rows.isEmpty {
                        Text("還沒有\(filter.rawValue)紀錄，寫完一回就填進來。")
                            .foregroundStyle(.secondary)
                    } else {
                        Chart {
                            ForEach(rows) { r in
                                LineMark(x: .value("日期", r.date),
                                        y: .value("估算級分", filter.estimatedLevel(raw: r.rawScore)))
                                PointMark(x: .value("日期", r.date),
                                          y: .value("估算級分", filter.estimatedLevel(raw: r.rawScore)))
                            }
                            RuleMark(y: .value("前標", Double(filter.frontBenchmarkLevel)))
                                .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                                .foregroundStyle(.secondary)
                                .annotation(position: .top, alignment: .leading) {
                                    Text("前標約 \(filter.frontBenchmarkLevel) 級")
                                        .font(.caption2).foregroundStyle(.secondary)
                                }
                        }
                        .chartYScale(domain: 0...15)
                        .frame(height: 180)
                        .foregroundStyle(.primary)
                    }
                }
                Section("紀錄") {
                    ForEach(store.scores.sorted { $0.date > $1.date }) { r in
                        let level = r.subject.estimatedLevel(raw: r.rawScore)
                        let gap = Double(r.subject.frontBenchmarkLevel) - level
                        VStack(alignment: .leading, spacing: 2) {
                            HStack {
                                Text("\(r.year) \(r.subject.rawValue)").font(.headline)
                                Spacer()
                                Text("\(Int(r.rawScore)) 分・約 \(level, specifier: "%.1f") 級")
                            }
                            Text(gap <= 0 ? "已達前標約值" :
                                 "離前標約差 \(gap, specifier: "%.1f") 級（原始分約再 +\(max(0, r.subject.rawForLevel(Double(r.subject.frontBenchmarkLevel)) - r.rawScore), specifier: "%.0f")）")
                                .font(.caption).foregroundStyle(.secondary)
                            if !r.note.isEmpty {
                                Text(r.note).font(.caption).foregroundStyle(.secondary)
                            }
                        }
                    }
                    .onDelete { idx in
                        let sorted = store.scores.sorted { $0.date > $1.date }
                        idx.forEach { store.scores.removeAll { $0.id == sorted[$0].id } }
                    }
                }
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
