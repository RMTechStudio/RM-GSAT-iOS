import Foundation

struct DayTask: Identifiable, Hashable {
    let id: String      // yyyy-MM-dd-index
    let title: String
    let detail: String
}

struct DayPlan: Identifiable {
    let date: Date
    let tasks: [DayTask]
    var id: String { ScheduleData.key(for: date) }
}

enum ScheduleData {
    static let examDate: Date = makeDate(2027, 1, 22)
    static let startDate: Date = makeDate(2026, 12, 22)
    static let endDate: Date = makeDate(2027, 1, 21)

    static func makeDate(_ y: Int, _ m: Int, _ d: Int) -> Date {
        var c = DateComponents(); c.year = y; c.month = m; c.day = d
        c.timeZone = TimeZone(identifier: "Asia/Taipei")
        return Calendar(identifier: .gregorian).date(from: c)!
    }

    static func key(for date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.timeZone = TimeZone(identifier: "Asia/Taipei")
        return f.string(from: date)
    }

    static func countdownDays(from now: Date = Date()) -> Int {
        let cal = Calendar(identifier: .gregorian)
        let a = cal.startOfDay(for: now)
        let b = cal.startOfDay(for: examDate)
        return max(0, cal.dateComponents([.day], from: a, to: b).day ?? 0)
    }

    // 主歷屆：日期 -> (標題, 限時分鐘)
    static let papers: [String: (String, Int)] = [
        "2026-12-22": ("115 數A", 100), "2026-12-23": ("115 自然", 110),
        "2026-12-25": ("115 國綜（在家，總圖休館）", 80),
        "2026-12-26": ("115 英文", 100), "2026-12-27": ("114 數A", 100),
        "2026-12-29": ("114 自然", 110), "2026-12-30": ("114 英文", 100),
        "2027-01-01": ("114 國綜（在家，總圖休館）", 80),
        "2027-01-02": ("113 數A", 100), "2027-01-03": ("113 自然", 110),
        "2027-01-05": ("113 英文", 100), "2027-01-06": ("112 數A", 100),
        "2027-01-08": ("112 自然", 110), "2027-01-09": ("112 英文", 100),
        "2027-01-10": ("111 數A", 100), "2027-01-12": ("111 自然", 110),
        "2027-01-13": ("111 英文", 100),
        "2027-01-15": ("數A＋自然錯題重做", 110),
        "2027-01-16": ("英文錯題重做＋作文 1 篇", 100),
        "2027-01-17": ("113 國綜", 80),
    ]

    // 數學小練章節
    static let mathChapters: [String: String] = [
        "2026-12-22": "三角函數 1：正弦／餘弦定理",
        "2026-12-23": "向量 1：內積、投影",
        "2026-12-24": "三角函數 2：和差角、倍角",
        "2026-12-25": "向量 2：平面向量幾何應用（在家）",
        "2026-12-26": "三角函數 3：圖形與週期＋錯的題型",
        "2026-12-27": "向量 3：空間向量、平面方程式",
        "2026-12-28": "數列與級數", "2026-12-29": "指數與對數",
        "2026-12-30": "多項式", "2026-12-31": "排列組合與機率",
        "2027-01-01": "數據分析（在家）", "2027-01-02": "直線與圓",
        "2027-01-03": "矩陣",
        "2027-01-04": "三角函數 4：只挑錯過的題型",
        "2027-01-05": "向量 4：只挑錯過的題型",
    ]

    static func plan(for date: Date) -> DayPlan {
        let k = key(for: date)
        let cal = Calendar(identifier: .gregorian)
        let weekday = cal.component(.weekday, from: date) // 1=日
        var raw: [(String, String)] = []

        // 數學小練（每天，1/19 後只寫基本題）
        if date <= makeDate(2027, 1, 18) {
            let chapter = mathChapters[k] ?? "依錯題統計決定（三角／向量至少每三天一次）"
            let whereText = (weekday == 1 || weekday == 7) ? "圖書館寫歷屆前" : "學校午休前"
            raw.append(("數學小練 8–10 題", "\(chapter)・\(whereText)・限時約 25 分鐘"))
        } else if date <= endDate {
            raw.append(("數學基本題限時練", "只練會的，拚零失誤・保持手感"))
        }

        if let (title, minutes) = papers[k] {
            let place: String
            if k == "2026-12-25" || k == "2027-01-01" { place = "在家" }
            else if weekday == 1 || weekday == 7 { place = "上午圖書館 09:00" }
            else { place = "晚上圖書館 18:00" }
            raw.append((title, "\(place)・限時 \(minutes) 分鐘・手機放包包"))
            raw.append(("訂正＋翻講義補單元", "錯題標粗／不／時・分數和錯題號傳給 Muse"))
        } else if date >= startDate && date <= endDate {
            switch weekday {
            case 2: // 週一補習
                raw.append(("補習到 22:00 多", "不排歷屆・睡前最多翻 10 分鐘錯題清單"))
            case 5: // 週四補習班
                if k == "2027-01-21" {
                    raw.append(("準備准考證文具、看考場", "補習班只做輕量複習・早睡"))
                } else {
                    raw.append(("補習班輕量複習", "訂正錯題・翻講義公式・背英文單字片語"))
                }
            default:
                if k == "2027-01-19" {
                    raw.append(("弱單元講義複習", "晚上圖書館・降量保持手感"))
                } else if k == "2027-01-20" {
                    raw.append(("自然公式＋圖表判讀", "晚上圖書館・英文單字片語輕量複習"))
                } else if k == "2027-01-14" {
                    raw.append(("緩衝日", "補落後的進度或休息・翻錯題清單"))
                } else {
                    raw.append(("圖書館複習", "訂正＋翻講義補不熟單元"))
                }
            }
        }
        let tasks = raw.enumerated().map { DayTask(id: "\(k)-\($0.offset)", title: $0.element.0, detail: $0.element.1) }
        return DayPlan(date: date, tasks: tasks)
    }

    static func allPlans() -> [DayPlan] {
        var result: [DayPlan] = []
        var d = startDate
        let cal = Calendar(identifier: .gregorian)
        while d <= endDate {
            result.append(plan(for: d))
            d = cal.date(byAdding: .day, value: 1, to: d)!
        }
        return result
    }
}
