import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            HomeView().tabItem { Label("首頁", systemImage: "house") }
            ScheduleView().tabItem { Label("排程", systemImage: "calendar") }
            ScoresView().tabItem { Label("分數", systemImage: "chart.line.uptrend.xyaxis") }
            TimerView().tabItem { Label("計時", systemImage: "timer") }
        }
    }
}

struct TaskRow: View {
    @EnvironmentObject var store: Store
    let task: DayTask
    var body: some View {
        Button { store.toggle(task.id) } label: {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: store.checkins.contains(task.id) ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(store.checkins.contains(task.id) ? .primary : .secondary)
                VStack(alignment: .leading, spacing: 2) {
                    Text(task.title)
                        .strikethrough(store.checkins.contains(task.id))
                        .foregroundStyle(store.checkins.contains(task.id) ? .secondary : .primary)
                    Text(task.detail).font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
            }
            .contentShape(Rectangle())
            .padding(.vertical, 4)
        }
        .buttonStyle(.plain)
    }
}

struct HomeView: View {
    @EnvironmentObject var store: Store
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("學測倒數").font(.subheadline).foregroundStyle(.secondary)
                        HStack(alignment: .firstTextBaseline, spacing: 6) {
                            Text("\(ScheduleData.countdownDays())")
                                .font(.system(size: 72, weight: .bold, design: .rounded))
                            Text("天").font(.title3).foregroundStyle(.secondary)
                        }
                        Text("2027 年 1 月 22 日・英文／數A／自然往前標靠近")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                    let today = ScheduleData.plan(for: Date())
                    VStack(alignment: .leading, spacing: 8) {
                        Text("今天任務").font(.headline)
                        if today.tasks.isEmpty {
                            Text("今天沒有排定任務，休息或自由複習。").foregroundStyle(.secondary)
                        }
                        ForEach(today.tasks) { TaskRow(task: $0) }
                    }
                    let done = today.tasks.filter { store.checkins.contains($0.id) }.count
                    if !today.tasks.isEmpty {
                        Text("完成 \(done)／\(today.tasks.count)")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                    Text("寫歷屆時用 YPT 鎖 app 計時，手機放包包；寫完回來打卡填分數。")
                        .font(.footnote).foregroundStyle(.secondary)
                }
                .padding(24)
            }
            .navigationTitle("學測衝刺")
        }
    }
}

struct ScheduleView: View {
    var body: some View {
        NavigationStack {
            List(ScheduleData.allPlans()) { plan in
                Section {
                    ForEach(plan.tasks) { TaskRow(task: $0) }
                } header: {
                    Text(plan.date, format: .dateTime.month().day().weekday())
                }
            }
            .navigationTitle("32 天排程")
        }
    }
}
