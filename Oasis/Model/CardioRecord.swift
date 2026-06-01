import CoreData

struct CardioRecordData: Identifiable, Equatable {
    let id: UUID
    var exerciseType: String
    var duration: Double
    var distance: Double
    var calories: Int32
    var timestamp: Date
    var notes: String?
}

@objc(CardioRecord)
final class CardioRecord: NSManagedObject {
    @NSManaged var id: UUID
    @NSManaged var exerciseType: String
    @NSManaged var duration: Double
    @NSManaged var distance: Double
    @NSManaged var calories: Int32
    @NSManaged var timestamp: Date
    @NSManaged var notes: String?

    var dataValue: CardioRecordData {
        CardioRecordData(
            id: id,
            exerciseType: exerciseType,
            duration: duration,
            distance: distance,
            calories: calories,
            timestamp: timestamp,
            notes: notes
        )
    }
}

extension CardioRecord: Identifiable {
    static func entityDescription() -> NSEntityDescription {
        let entity = NSEntityDescription()
        entity.name = "CardioRecord"
        entity.managedObjectClassName = NSStringFromClass(CardioRecord.self)

        let idAttr = NSAttributeDescription()
        idAttr.name = "id"
        idAttr.attributeType = .UUIDAttributeType
        idAttr.isOptional = false

        let typeAttr = NSAttributeDescription()
        typeAttr.name = "exerciseType"
        typeAttr.attributeType = .stringAttributeType
        typeAttr.isOptional = false

        let durationAttr = NSAttributeDescription()
        durationAttr.name = "duration"
        durationAttr.attributeType = .doubleAttributeType
        durationAttr.isOptional = false
        durationAttr.defaultValue = NSNumber(value: 0)

        let distanceAttr = NSAttributeDescription()
        distanceAttr.name = "distance"
        distanceAttr.attributeType = .doubleAttributeType
        distanceAttr.isOptional = false
        distanceAttr.defaultValue = NSNumber(value: 0)

        let caloriesAttr = NSAttributeDescription()
        caloriesAttr.name = "calories"
        caloriesAttr.attributeType = .integer32AttributeType
        caloriesAttr.isOptional = false
        caloriesAttr.defaultValue = NSNumber(value: 0)

        let timestampAttr = NSAttributeDescription()
        timestampAttr.name = "timestamp"
        timestampAttr.attributeType = .dateAttributeType
        timestampAttr.isOptional = false

        let notesAttr = NSAttributeDescription()
        notesAttr.name = "notes"
        notesAttr.attributeType = .stringAttributeType
        notesAttr.isOptional = true

        entity.properties = [
            idAttr, typeAttr, durationAttr, distanceAttr, caloriesAttr,
            timestampAttr, notesAttr,
        ]
        return entity
    }
}
