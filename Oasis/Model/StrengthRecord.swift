import CoreData

struct StrengthRecordData: Identifiable, Equatable {
    let id: UUID
    let sessionId: UUID
    var exerciseName: String
    var sets: Int16
    var reps: Int16
    var weight: Double
    var timestamp: Date
    var notes: String?
}

@objc(StrengthRecord)
final class StrengthRecord: NSManagedObject {
    @NSManaged var id: UUID
    @NSManaged var sessionId: UUID
    @NSManaged var exerciseName: String
    @NSManaged var sets: Int16
    @NSManaged var reps: Int16
    @NSManaged var weight: Double
    @NSManaged var timestamp: Date
    @NSManaged var notes: String?

    var dataValue: StrengthRecordData {
        StrengthRecordData(
            id: id,
            sessionId: sessionId,
            exerciseName: exerciseName,
            sets: sets,
            reps: reps,
            weight: weight,
            timestamp: timestamp,
            notes: notes
        )
    }
}

extension StrengthRecord: Identifiable {
    static func entityDescription() -> NSEntityDescription {
        let entity = NSEntityDescription()
        entity.name = "StrengthRecord"
        entity.managedObjectClassName = NSStringFromClass(StrengthRecord.self)

        let idAttr = NSAttributeDescription()
        idAttr.name = "id"
        idAttr.attributeType = .UUIDAttributeType
        idAttr.isOptional = false

        let sessionIdAttr = NSAttributeDescription()
        sessionIdAttr.name = "sessionId"
        sessionIdAttr.attributeType = .UUIDAttributeType
        sessionIdAttr.isOptional = false

        let nameAttr = NSAttributeDescription()
        nameAttr.name = "exerciseName"
        nameAttr.attributeType = .stringAttributeType
        nameAttr.isOptional = false

        let setsAttr = NSAttributeDescription()
        setsAttr.name = "sets"
        setsAttr.attributeType = .integer16AttributeType
        setsAttr.isOptional = false
        setsAttr.defaultValue = NSNumber(value: 1)

        let repsAttr = NSAttributeDescription()
        repsAttr.name = "reps"
        repsAttr.attributeType = .integer16AttributeType
        repsAttr.isOptional = false
        repsAttr.defaultValue = NSNumber(value: 1)

        let weightAttr = NSAttributeDescription()
        weightAttr.name = "weight"
        weightAttr.attributeType = .doubleAttributeType
        weightAttr.isOptional = false
        weightAttr.defaultValue = NSNumber(value: 0)

        let timestampAttr = NSAttributeDescription()
        timestampAttr.name = "timestamp"
        timestampAttr.attributeType = .dateAttributeType
        timestampAttr.isOptional = false

        let notesAttr = NSAttributeDescription()
        notesAttr.name = "notes"
        notesAttr.attributeType = .stringAttributeType
        notesAttr.isOptional = true

        entity.properties = [
            idAttr, sessionIdAttr, nameAttr, setsAttr, repsAttr,
            weightAttr, timestampAttr, notesAttr,
        ]
        return entity
    }
}
