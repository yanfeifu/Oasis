import Foundation
import Combine

final class HistoryViewModel: ObservableObject {
    @Published var filterType: RecordType?
    @Published var searchText: String = ""
    @Published var allRecords: [AnyRecord] = []

    private let store = FitnessStore.shared
    private var cancellables = Set<AnyCancellable>()

    var filteredRecords: [AnyRecord] {
        var records = allRecords
        if let type = filterType {
            records = records.filter { $0.recordType == type }
        }
        let text = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if !text.isEmpty {
            records = records.filter { record in
                switch record {
                case .strength(let d):
                    return d.exerciseName.localizedCaseInsensitiveContains(text)
                case .cardio(let d):
                    return d.exerciseType.localizedCaseInsensitiveContains(text)
                case .metric:
                    return "身体数据".localizedCaseInsensitiveContains(text)
                }
            }
        }
        return records
    }

    var groupedRecords: [(dateLabel: String, records: [AnyRecord])] {
        let groups = Dictionary(grouping: filteredRecords) { record -> String in
            let cal = Calendar.current
            if cal.isDateInToday(record.timestamp) {
                return "今天"
            } else if cal.isDateInYesterday(record.timestamp) {
                return "昨天"
            } else if cal.isDate(record.timestamp, equalTo: Date(), toGranularity: .weekOfYear) {
                let formatter = DateFormatter()
                formatter.locale = Locale(identifier: "zh_CN")
                formatter.dateFormat = "EEEE"
                return formatter.string(from: record.timestamp)
            } else {
                let formatter = DateFormatter()
                formatter.locale = Locale(identifier: "zh_CN")
                formatter.dateFormat = "MM月dd日"
                return formatter.string(from: record.timestamp)
            }
        }
        return groups
            .map { ($0.key, $0.value.sorted { $0.timestamp > $1.timestamp }) }
            .sorted { lhs, rhs in
                (lhs.1.first?.timestamp ?? Date.distantPast) > (rhs.1.first?.timestamp ?? Date.distantPast)
            }
    }

    init() {
        Publishers.CombineLatest3(
            store.$strengthRecords,
            store.$cardioRecords,
            store.$bodyMetrics
        )
        .receive(on: DispatchQueue.main)
        .sink { [weak self] strength, cardio, metrics in
            var records: [AnyRecord] = []
            records.append(contentsOf: strength.map { AnyRecord.strength($0) })
            records.append(contentsOf: cardio.map { AnyRecord.cardio($0) })
            records.append(contentsOf: metrics.map { AnyRecord.metric($0) })
            self?.allRecords = records.sorted { $0.timestamp > $1.timestamp }
        }
        .store(in: &cancellables)
    }

    func deleteRecord(_ record: AnyRecord) {
        switch record {
        case .strength(let d):
            store.deleteStrengthRecord(d)
        case .cardio(let d):
            store.deleteCardioRecord(d)
        case .metric(let d):
            store.deleteBodyMetric(d)
        }
    }
}
