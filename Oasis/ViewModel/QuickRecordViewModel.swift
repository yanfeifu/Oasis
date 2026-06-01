import Foundation
import Combine

struct StrengthFormEntry: Identifiable {
    let id = UUID()
    var exerciseName: String = ""
    var sets: Int = 3
    var reps: Int = 10
    var weight: Double = 0
}

final class QuickRecordViewModel: ObservableObject {
    @Published var selectedType: RecordType = .strength

    // Strength
    @Published var strengthExercises: [StrengthFormEntry] = [StrengthFormEntry()]

    // Cardio
    @Published var cardioType: CardioType = .running
    @Published var cardioDuration: String = ""
    @Published var cardioDistance: String = ""

    // Body Metric
    @Published var bodyWeight: String = ""
    @Published var bodyFatPercentage: String = ""

    // Shared
    @Published var recordDate: Date = Date()
    @Published var recordNotes: String = ""

    private let store = FitnessStore.shared
    private var cancellables = Set<AnyCancellable>()

    // Estimated calories display
    @Published var estimatedCalories: String = ""

    init() {
        // Reactively calculate calories when type/duration/distance changes
        Publishers.CombineLatest3($cardioType, $cardioDuration, $cardioDistance)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] type, durStr, distStr in
                self?.updateEstimatedCalories(type: type, durStr: durStr, distStr: distStr)
            }
            .store(in: &cancellables)
    }

    private func updateEstimatedCalories(type: CardioType, durStr: String, distStr: String) {
        guard let duration = Double(durStr), duration > 0 else {
            estimatedCalories = ""
            return
        }
        let distance = Double(distStr) ?? 0
        let weight = latestUserWeight()
        let met = metValue(for: type, distance: distance, duration: duration)
        let hours = duration / 60.0
        let calories = met * weight * hours
        estimatedCalories = String(format: "%.0f", calories)
    }

    private var estimatedCaloriesInt: Int32 {
        Int32(estimatedCalories) ?? 0
    }

    func addExercise() {
        strengthExercises.append(StrengthFormEntry())
    }

    func removeExercise(at index: Int) {
        guard strengthExercises.count > 1 else { return }
        strengthExercises.remove(at: index)
    }

    func save() -> Bool {
        switch selectedType {
        case .strength:
            return saveStrength()
        case .cardio:
            return saveCardio()
        case .metric:
            return saveMetric()
        }
    }

    func resetForm() {
        strengthExercises = [StrengthFormEntry()]
        cardioType = .running
        cardioDuration = ""
        cardioDistance = ""
        bodyWeight = ""
        bodyFatPercentage = ""
        recordDate = Date()
        recordNotes = ""
    }

    // MARK: - Private

    private func saveStrength() -> Bool {
        let valid = strengthExercises.filter {
            !$0.exerciseName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
        guard !valid.isEmpty else { return false }

        let exercises = valid.map { entry -> (name: String, sets: Int16, reps: Int16, weight: Double) in
            (entry.exerciseName.trimmingCharacters(in: .whitespacesAndNewlines),
             Int16(entry.sets),
             Int16(entry.reps),
             entry.weight)
        }
        store.addStrengthRecords(exercises, notes: recordNotes.isEmpty ? nil : recordNotes, date: recordDate)
        return true
    }

    private func saveCardio() -> Bool {
        let duration = Double(cardioDuration) ?? 0
        let distance = Double(cardioDistance) ?? 0
        guard duration > 0 || distance > 0 else { return false }

        store.addCardioRecord(
            type: cardioType,
            duration: duration,
            distance: distance,
            calories: estimatedCaloriesInt,
            notes: recordNotes.isEmpty ? nil : recordNotes,
            date: recordDate
        )
        return true
    }

    // MARK: - Calorie calculation helpers

    private func latestUserWeight() -> Double {
        if let latest = store.bodyMetrics.first {
            return latest.weight
        }
        return 70 // default weight in kg
    }

    private func metValue(for type: CardioType, distance: Double, duration: Double) -> Double {
        let speed: Double = duration > 0 ? (distance / (duration / 60.0)) : 0 // km/h
        switch type {
        case .running:
            if speed <= 0 { return 8 }
            if speed < 8 { return 8 }
            if speed < 10 { return 10 }
            if speed < 12 { return 12 }
            return 14
        case .swimming:
            return 8
        case .cycling:
            if speed <= 0 { return 6 }
            if speed < 16 { return 4 }
            if speed < 20 { return 6 }
            if speed < 23 { return 8 }
            if speed < 26 { return 10 }
            return 12
        case .elliptical:
            return 5
        case .rowing:
            return 7
        case .walking:
            if speed <= 0 { return 3 }
            if speed < 5 { return 3 }
            if speed < 6.5 { return 4 }
            return 5
        case .other:
            return 5
        }
    }

    private func saveMetric() -> Bool {
        guard let weight = Double(bodyWeight), weight > 0 else { return false }
        let bf = Double(bodyFatPercentage)
        store.addBodyMetric(
            weight: weight,
            bodyFatPercentage: bf,
            notes: recordNotes.isEmpty ? nil : recordNotes,
            date: recordDate
        )
        return true
    }
}
