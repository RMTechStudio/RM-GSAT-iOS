import WidgetKit
import SwiftUI

// 不依賴 App Group：小工具自行依日期計算倒數與今日任務，
// 簽名證書不支援 App Group 時也能正常顯示（打勾狀態不同步）。

struct GSATEntry: TimelineEntry {
    let date: Date
    let countdown: Int
    let tasks: [DayTask]
}

struct GSATProvider: TimelineProvider {
    func placeholder(in context: Context) -> GSATEntry {
        GSATEntry(date: Date(), countdown: ScheduleData.countdownDays(),
                  tasks: ScheduleData.plan(for: Date()).tasks)
    }
    func getSnapshot(in context: Context, completion: @escaping (GSATEntry) -> Void) {
        completion(placeholder(in: context))
    }
    func getTimeline(in context: Context, completion: @escaping (Timeline<GSATEntry>) -> Void) {
        let cal = Calendar.current
        var entries: [GSATEntry] = []
        for offset in 0..<7 {
            if let day = cal.date(byAdding: .day, value: offset,
                                  to: cal.startOfDay(for: Date())) {
                entries.append(GSATEntry(date: day,
                                         countdown: ScheduleData.countdownDays(from: day),
                                         tasks: ScheduleData.plan(for: day).tasks))
            }
        }
        completion(Timeline(entries: entries, policy: .atEnd))
    }
}

struct GSATWidgetView: View {
    @Environment(\.widgetFamily) var family
    let entry: GSATEntry

    var body: some View {
        VStack(alignment: .leading, spacing: family == .systemSmall ? 2 : 8) {
            Text("學測倒數").font(.caption).foregroundStyle(.secondary)
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text("\(entry.countdown)")
                    .font(.system(size: family == .systemSmall ? 56 : 72,
                                  weight: .bold, design: .rounded))
                    .minimumScaleFactor(0.6).lineLimit(1)
                Text("天").font(.headline).foregroundStyle(.secondary)
            }
            if family != .systemSmall {
                Divider()
                if entry.tasks.isEmpty {
                    Text("今天自由複習").font(.footnote).foregroundStyle(.secondary)
                } else {
                    ForEach(Array(entry.tasks.prefix(family == .systemLarge ? 5 : 3))) { task in
                        HStack(alignment: .top, spacing: 6) {
                            Image(systemName: "circle").font(.caption)
                                .foregroundStyle(.secondary)
                            VStack(alignment: .leading, spacing: 1) {
                                Text(task.title).font(.footnote).lineLimit(1)
                                if family == .systemLarge {
                                    Text(task.detail).font(.caption2)
                                        .foregroundStyle(.secondary).lineLimit(1)
                                }
                            }
                        }
                    }
                }
            } else if let first = entry.tasks.first {
                Text(first.title).font(.caption).foregroundStyle(.secondary).lineLimit(2)
            }
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .containerBackground(.background, for: .widget)
    }
}

struct GSATWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "RMGSATCountdown", provider: GSATProvider()) { entry in
            GSATWidgetView(entry: entry)
        }
        .configurationDisplayName("學測倒數")
        .description("大字倒數天數與今日任務")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

@main
struct RMGSATWidgetsBundle: WidgetBundle {
    var body: some Widget { GSATWidget() }
}
