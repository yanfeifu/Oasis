import SwiftUI
import AppKit

struct HistoryRowView: View {
    let record: AnyRecord
    var onDelete: ((AnyRecord) -> Void)?

    @State private var isHovered = false

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: record.recordType.iconName)
                .font(.system(size: 12))
                .foregroundColor(.secondary)
                .frame(width: 20)

            VStack(alignment: .leading, spacing: 2) {
                recordTitle
                    .font(.system(size: 13))
                    .lineLimit(1)

                Text(record.timestamp.timeDisplay)
                    .font(.system(size: 10))
                    .foregroundColor(.secondary)
            }

            Spacer()

            if isHovered {
                Button(action: { onDelete?(record) }) {
                    Image(systemName: "trash")
                        .font(.system(size: 11))
                }
                .buttonStyle(.plain)
                .foregroundColor(.secondary)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .contentShape(Rectangle())
        .onHover { isHovered = $0 }
        .contextMenu {
            Button("删除") { onDelete?(record) }
            Button("复制为文本") {
                let text: String
                switch record {
                case .strength(let d):
                    text = "\(d.exerciseName) \(formatSetsReps(sets: d.sets, reps: d.reps, weight: d.weight))"
                case .cardio(let d):
                    text = "\(d.exerciseType) \(formatDuration(d.duration)) \(formatDistance(d.distance)) \(formatCalories(d.calories))"
                case .metric(let d):
                    var s = "体重 \(String(format: "%.1f", d.weight))kg"
                    if let bf = d.bodyFatPercentage {
                        s += " 体脂率 \(String(format: "%.1f", bf))%"
                    }
                    text = s
                }
                NSPasteboard.general.clearContents()
                NSPasteboard.general.setString(text, forType: .string)
            }
        }
    }

    @ViewBuilder
    private var recordTitle: some View {
        switch record {
        case .strength(let d):
            Text("\(d.exerciseName) ")
                .foregroundColor(.primary)
            + Text(formatSetsReps(sets: d.sets, reps: d.reps, weight: d.weight))
                .foregroundColor(.secondary)
        case .cardio(let d):
            Text("\(d.exerciseType) ")
                .foregroundColor(.primary)
            + Text("\(formatDuration(d.duration))")
                .foregroundColor(.secondary)
            + Text(d.distance > 0 ? " · \(formatDistance(d.distance))" : "")
                .foregroundColor(.secondary)
            + Text(d.calories > 0 ? " · \(formatCalories(d.calories))" : "")
                .foregroundColor(.secondary)
        case .metric(let d):
            Text("体重 \(String(format: "%.1f", d.weight))kg")
                .foregroundColor(.primary)
            + Text(d.bodyFatPercentage.map { " 体脂率 \(String(format: "%.1f", $0))%" } ?? "")
                .foregroundColor(.secondary)
        }
    }
}
