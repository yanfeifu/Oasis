import CoreData

struct BodyMetricRecordData: Identifiable, Equatable {
    let id: UUID
    var weight: Double
    var bodyFatPercentage: Double?
    var timestamp: Date
    var notes: String?
}

@objc(BodyMetric)
final class BodyMetric: NSManagedObject {
    @NSManaged var id: UUID
    @NSManaged var weight: Double
    @NSManaged var bodyFatPercentage: NSNumber?
    @NSManaged var timestamp: Date
    @NSManaged var notes: String?

    var dataValue: BodyMetricRecordData {
        BodyMetricRecordData(
            id: id,
            weight: weight,
            bodyFatPercentage: bodyFatPercentage?.doubleValue,
            timestamp: timestamp,
            notes: notes
        )
    }
}

extension BodyMetric: Identifiable {
    static func entityDescription() -> NSEntityDescription {
        let entity = NSEntityDescription()
        entity.name = "BodyMetric"
        entity.managedObjectClassName = NSStringFromClass(BodyMetric.self)

        let idAttr = NSAttributeDescription()
        idAttr.name = "id"
        idAttr.attributeType = .UUIDAttributeType
        idAttr.isOptional = false

        let weightAttr = NSAttributeDescription()
        weightAttr.name = "weight"
        weightAttr.attributeType = .doubleAttributeType
        weightAttr.isOptional = false
        weightAttr.defaultValue = NSNumber(value: 0)

        let bodyFatAttr = NSAttributeDescription()
        bodyFatAttr.name = "bodyFatPercentage"
        bodyFatAttr.attributeType = .doubleAttributeType
        bodyFatAttr.isOptional = true

        let timestampAttr = NSAttributeDescription()
        timestampAttr.name = "timestamp"
        timestampAttr.attributeType = .dateAttributeType
        timestampAttr.isOptional = false

        let notesAttr = NSAttributeDescription()
        notesAttr.name = "notes"
        notesAttr.attributeType = .stringAttributeType
        notesAttr.isOptional = true

        entity.properties = [
            idAttr, weightAttr, bodyFatAttr, timestampAttr, notesAttr,
        ]
        return entity
    }
}
