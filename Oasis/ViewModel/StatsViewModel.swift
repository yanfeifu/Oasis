import Foundation
import Combine

final class StatsViewModel: ObservableObject {
    @Published var weeklyStrengthVolume: Double = 0
    @Published var weeklyCardioDuration: Double = 0
    @Published var weeklyWorkoutDays: Int = 0
    @Published var bodyWeightHistory: [(date: Date, weight: Double)] = []
    @Published var weeklyFrequency: [(weekday: String, count: Int)] = []

    private let store = FitnessStore.shared
    private var cancellables = Set<AnyCancellable>()

    init() {
        Publishers.CombineLatest3(
            store.$strengthRecords,
            store.$cardioRecords,
            store.$bodyMetrics
        )
        .receive(on: DispatchQueue.main)
        .sink { [weak self] _, _, _ in
            self?.computeStats()
        }
        .store(in: &cancellables)
    }

    private func computeStats() {
        let cal = Calendar.current
        let today = Date()
        guard let weekStart = cal.date(from: cal.dateComponents([.yearForWeekOfYear, .weekOfYear], from: today)) else {
            return
        }

        let allStrength = store.strengthRecords
        let allCardio = store.cardioRecords
        let allMetrics = store.bodyMetrics

        // Weekly strength volume
        weeklyStrengthVolume = allStrength
            .filter { $0.timestamp >= weekStart }
            .reduce(0) { $0 + Double($1.sets) * Double($1.reps) * $1.weight }

        // Weekly cardio duration
        weeklyCardioDuration = allCardio
            .filter { $0.timestamp >= weekStart }
            .reduce(0) { $0 + $1.duration }

        // Weekly workout days (unique days with any activity)
        var activeDays = Set<DateComponents>()
        for r in allStrength where r.timestamp >= weekStart {
            activeDays.insert(cal.dateComponents([.year, .month, .day], from: r.timestamp))
        }
        for r in allCardio where r.timestamp >= weekStart {
            activeDays.insert(cal.dateComponents([.year, .month, .day], from: r.timestamp))
        }
        weeklyWorkoutDays = activeDays.count

        // Body weight history (last 30 entries, ascending by date for chart)
        bodyWeightHistory = allMetrics
            .prefix(30)
            .map { ($0.timestamp, $0.weight) }
            .reversed()

        // Weekly frequency by weekday
        let weekdayNames = ["日", "一", "二", "三", "四", "五", "六"]
        let strengthWeek = allStrength.filter { $0.timestamp >= weekStart }
        let cardioWeek = allCardio.filter { $0.timestamp >= weekStart }
        var freq: [String: Int] = [:]
        for record in strengthWeek {
            let wd = cal.component(.weekday, from: record.timestamp) - 1
            let name = weekdayNames[wd]
            freq[name, default: 0] += 1
        }
        for record in cardioWeek {
            let wd = cal.component(.weekday, from: record.timestamp) - 1
            let name = weekdayNames[wd]
            freq[name, default: 0] += 1
        }
        weeklyFrequency = weekdayNames.map { ($0, freq[$0] ?? 0) }
    }
}
