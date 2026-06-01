import Foundation

enum RecordType: String, CaseIterable, Identifiable {
    case strength = "力量训练"
    case cardio = "有氧运动"
    case metric = "身体数据"

    var id: String { rawValue }

    var iconName: String {
        switch self {
        case .strength: return "figure.strengthtraining.traditional"
        case .cardio: return "figure.run"
        case .metric: return "scalemass"
        }
    }
}

enum CardioType: String, CaseIterable, Identifiable {
    case running = "跑步"
    case swimming = "游泳"
    case cycling = "骑行"
    case elliptical = "椭圆机"
    case rowing = "划船机"
    case walking = "步行"
    case other = "其他"

    var id: String { rawValue }
}

enum AnyRecord: Identifiable {
    case strength(StrengthRecordData)
    case cardio(CardioRecordData)
    case metric(BodyMetricRecordData)

    var id: UUID {
        switch self {
        case .strength(let d): return d.id
        case .cardio(let d): return d.id
        case .metric(let d): return d.id
        }
    }

    var timestamp: Date {
        switch self {
        case .strength(let d): return d.timestamp
        case .cardio(let d): return d.timestamp
        case .metric(let d): return d.timestamp
        }
    }

    var recordType: RecordType {
        switch self {
        case .strength: return .strength
        case .cardio: return .cardio
        case .metric: return .metric
        }
    }
}
