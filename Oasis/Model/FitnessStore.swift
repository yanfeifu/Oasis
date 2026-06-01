import CoreData
import Combine

final class FitnessStore: ObservableObject {
    static let shared = FitnessStore()

    @Published var strengthRecords: [StrengthRecordData] = []
    @Published var cardioRecords: [CardioRecordData] = []
    @Published var bodyMetrics: [BodyMetricRecordData] = []

    private let container: NSPersistentContainer

    init() {
        let model = NSManagedObjectModel()
        model.entities = [
            StrengthRecord.entityDescription(),
            CardioRecord.entityDescription(),
            BodyMetric.entityDescription(),
        ]

        container = NSPersistentContainer(name: "Oasis", managedObjectModel: model)

        let storeURL = FileManager.default
            .homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Application Support/Oasis")
        try? FileManager.default.createDirectory(at: storeURL, withIntermediateDirectories: true)

        let storeDescription = NSPersistentStoreDescription(url: storeURL.appendingPathComponent("Oasis.sqlite"))
        storeDescription.shouldMigrateStoreAutomatically = true
        storeDescription.shouldInferMappingModelAutomatically = true
        container.persistentStoreDescriptions = [storeDescription]

        container.loadPersistentStores { _, error in
            if let error = error {
                print("CoreData failed: \(error.localizedDescription)")
            }
        }

        container.viewContext.automaticallyMergesChangesFromParent = true
        fetchAll()
    }

    // MARK: - Add Strength

    func addStrengthRecords(_ exercises: [(name: String, sets: Int16, reps: Int16, weight: Double)], notes: String?, date: Date = Date()) {
        let sessionId = UUID()
        for ex in exercises {
            guard !ex.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { continue }
            let record = StrengthRecord(context: container.viewContext)
            record.id = UUID()
            record.sessionId = sessionId
            record.exerciseName = ex.name.trimmingCharacters(in: .whitespacesAndNewlines)
            record.sets = ex.sets
            record.reps = ex.reps
            record.weight = ex.weight
            record.timestamp = date
            record.notes = notes?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == true ? nil : notes
        }
        save()
        fetchStrengthRecords()
    }

    // MARK: - Add Cardio

    func addCardioRecord(type: CardioType, duration: Double, distance: Double, calories: Int32, notes: String?, date: Date = Date()) {
        let record = CardioRecord(context: container.viewContext)
        record.id = UUID()
        record.exerciseType = type.rawValue
        record.duration = duration
        record.distance = distance
        record.calories = calories
        record.timestamp = date
        record.notes = notes?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == true ? nil : notes
        save()
        fetchCardioRecords()
    }

    // MARK: - Add Body Metric

    func addBodyMetric(weight: Double, bodyFatPercentage: Double?, notes: String?, date: Date = Date()) {
        let record = BodyMetric(context: container.viewContext)
        record.id = UUID()
        record.weight = weight
        record.bodyFatPercentage = bodyFatPercentage.map { NSNumber(value: $0) }
        record.timestamp = date
        record.notes = notes?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == true ? nil : notes
        save()
        fetchBodyMetrics()
    }

    // MARK: - Delete

    func deleteStrengthRecord(_ data: StrengthRecordData) {
        strengthRecords.removeAll { $0.id == data.id }
        if let mo = findStrengthRecord(id: data.id) {
            container.viewContext.delete(mo)
            save()
        }
    }

    func deleteCardioRecord(_ data: CardioRecordData) {
        cardioRecords.removeAll { $0.id == data.id }
        if let mo = findCardioRecord(id: data.id) {
            container.viewContext.delete(mo)
            save()
        }
    }

    func deleteBodyMetric(_ data: BodyMetricRecordData) {
        bodyMetrics.removeAll { $0.id == data.id }
        if let mo = findBodyMetric(id: data.id) {
            container.viewContext.delete(mo)
            save()
        }
    }

    // MARK: - Persistence

    func save() {
        guard container.viewContext.hasChanges else { return }
        try? container.viewContext.save()
    }

    // MARK: - Private

    private func fetchAll() {
        fetchStrengthRecords()
        fetchCardioRecords()
        fetchBodyMetrics()
    }

    private func fetchStrengthRecords() {
        let request = NSFetchRequest<StrengthRecord>(entityName: "StrengthRecord")
        request.sortDescriptors = [NSSortDescriptor(key: "timestamp", ascending: false)]
        let managedObjects = (try? container.viewContext.fetch(request)) ?? []
        strengthRecords = managedObjects.map { $0.dataValue }
    }

    private func fetchCardioRecords() {
        let request = NSFetchRequest<CardioRecord>(entityName: "CardioRecord")
        request.sortDescriptors = [NSSortDescriptor(key: "timestamp", ascending: false)]
        let managedObjects = (try? container.viewContext.fetch(request)) ?? []
        cardioRecords = managedObjects.map { $0.dataValue }
    }

    private func fetchBodyMetrics() {
        let request = NSFetchRequest<BodyMetric>(entityName: "BodyMetric")
        request.sortDescriptors = [NSSortDescriptor(key: "timestamp", ascending: false)]
        let managedObjects = (try? container.viewContext.fetch(request)) ?? []
        bodyMetrics = managedObjects.map { $0.dataValue }
    }

    private func findStrengthRecord(id: UUID) -> StrengthRecord? {
        let request = NSFetchRequest<StrengthRecord>(entityName: "StrengthRecord")
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        request.fetchLimit = 1
        return try? container.viewContext.fetch(request).first
    }

    private func findCardioRecord(id: UUID) -> CardioRecord? {
        let request = NSFetchRequest<CardioRecord>(entityName: "CardioRecord")
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        request.fetchLimit = 1
        return try? container.viewContext.fetch(request).first
    }

    private func findBodyMetric(id: UUID) -> BodyMetric? {
        let request = NSFetchRequest<BodyMetric>(entityName: "BodyMetric")
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        request.fetchLimit = 1
        return try? container.viewContext.fetch(request).first
    }
}
