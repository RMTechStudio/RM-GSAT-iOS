import Foundation
import SwiftUI

enum Subject: String, CaseIterable, Codable, Identifiable {
    case mathA = "數A", natural = "自然", english = "英文", chinese = "國綜"
    var id: String { rawValue }
    var fullScore: Double { self == .natural ? 128 : 100 }
    var frontBenchmarkLevel: Int {
        switch self { case .english: return 11; case .mathA: return 10
        case .natural: return 12; case .chinese: return 12 }
    }
    // 近年級距約值：原始分 -> 級分錨點（估算用）
    var anchors: [(Double, Double)] {
        switch self {
        case .english: return [(0,0),(30,4),(42,6),(48,8),(55,10),(62,11),(72,12),(82,13),(100,15)]
        case .mathA:   return [(0,0),(20,4),(30,6),(38,7),(45,8),(52,10),(60,11),(72,12),(100,15)]
        case .natural: return [(0,0),(45,6),(60,8),(72,10),(80,11),(88,12),(100,13),(128,15)]
        case .chinese: return [(0,0),(40,6),(55,9),(65,11),(72,12),(82,13),(100,15)]
        }
    }
    func estimatedLevel(raw: Double) -> Double {
        let a = anchors
        if raw <= a.first!.0 { return a.first!.1 }
        for i in 1..<a.count where raw <= a[i].0 {
            let (x0,y0) = a[i-1]; let (x1,y1) = a[i]
            return y0 + (y1-y0) * (raw-x0) / max(1, x1-x0)
        }
        return 15
    }
    func rawForLevel(_ level: Double) -> Double {
        let a = anchors
        for i in 1..<a.count where level <= a[i].1 {
            let (x0,y0) = a[i-1]; let (x1,y1) = a[i]
            return x0 + (x1-x0) * (level-y0) / max(0.01, y1-y0)
        }
        return fullScore
    }
}

struct ScoreRecord: Identifiable, Codable {
    var id = UUID()
    var date: Date = Date()
    var year: Int = 115
    var subject: Subject = .mathA
    var rawScore: Double = 0
    var note: String = ""
}

@MainActor
final class Store: ObservableObject {
    @Published var checkins: Set<String> = [] { didSet { save() } }
    @Published var scores: [ScoreRecord] = [] { didSet { save() } }
    private let defaults = UserDefaults.standard
    private var loading = true

    init() {
        if let d = defaults.data(forKey: "checkins"),
           let v = try? JSONDecoder().decode(Set<String>.self, from: d) { checkins = v }
        if let d = defaults.data(forKey: "scores"),
           let v = try? JSONDecoder().decode([ScoreRecord].self, from: d) { scores = v }
        loading = false
    }
    private func save() {
        guard !loading else { return }
        if let d = try? JSONEncoder().encode(checkins) { defaults.set(d, forKey: "checkins") }
        if let d = try? JSONEncoder().encode(scores) { defaults.set(d, forKey: "scores") }
    }
    func toggle(_ taskId: String) {
        if checkins.contains(taskId) { checkins.remove(taskId) } else { checkins.insert(taskId) }
    }
}
