import SwiftUI

struct StrengthFormView: View {
    @ObservedObject var viewModel: QuickRecordViewModel

    var body: some View {
        VStack(spacing: 8) {
            ForEach(Array(viewModel.strengthExercises.enumerated()), id: \.element.id) { index, _ in
                VStack(spacing: 6) {
                    HStack {
                        TextField("动作名称", text: Binding(
                            get: { viewModel.strengthExercises[safe: index]?.exerciseName ?? "" },
                            set: { viewModel.strengthExercises[safe: index]?.exerciseName = $0 }
                        ))
                        .textFieldStyle(.roundedBorder)
                        .font(.system(size: 13))

                        if viewModel.strengthExercises.count > 1 {
                            Button(action: { viewModel.removeExercise(at: index) }) {
                                Image(systemName: "minus.circle.fill")
                                    .foregroundColor(.secondary)
                                    .font(.system(size: 14))
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    HStack(spacing: 10) {
                        stepperField(label: "组数", value: Binding(
                            get: { Double(viewModel.strengthExercises[safe: index]?.sets ?? 3) },
                            set: { viewModel.strengthExercises[safe: index]?.sets = Int($0) }
                        ), range: 1...20)

                        stepperField(label: "次数", value: Binding(
                            get: { Double(viewModel.strengthExercises[safe: index]?.reps ?? 10) },
                            set: { viewModel.strengthExercises[safe: index]?.reps = Int($0) }
                        ), range: 1...50)

                        labeledField(label: "重量", suffix: "kg", text: Binding(
                            get: {
                                let w = viewModel.strengthExercises[safe: index]?.weight ?? 0
                                return w == 0 ? "" : String(format: "%.1f", w)
                            },
                            set: { viewModel.strengthExercises[safe: index]?.weight = Double($0) ?? 0 }
                        ))
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 4)
                .background(Color.primary.opacity(0.04))
                .clipShape(RoundedRectangle(cornerRadius: 8))

                if index < viewModel.strengthExercises.count - 1 {
                    Divider()
                        .padding(.horizontal, 12)
                }
            }

            Button(action: { viewModel.addExercise() }) {
                Label("添加动作", systemImage: "plus.circle.fill")
                    .font(.system(size: 12))
            }
            .buttonStyle(.plain)
            .foregroundColor(.accentColor)
            .padding(.top, 4)
        }
    }

    private func stepperField(label: String, value: Binding<Double>, range: ClosedRange<Double>) -> some View {
        HStack(spacing: 4) {
            Text(label)
                .font(.system(size: 11))
                .foregroundColor(.secondary)
            Stepper("", value: value, in: range)
                .labelsHidden()
                .scaleEffect(0.8)
            Text("\(Int(value.wrappedValue))")
                .font(.system(size: 12, weight: .medium))
                .frame(minWidth: 20, alignment: .center)
        }
        .frame(maxWidth: .infinity)
    }

    private func labeledField(label: String, suffix: String, text: Binding<String>) -> some View {
        HStack(spacing: 4) {
            Text(label)
                .font(.system(size: 11))
                .foregroundColor(.secondary)
            TextField("0", text: text)
                .textFieldStyle(.roundedBorder)
                .font(.system(size: 12))
                .frame(width: 60)
            Text(suffix)
                .font(.system(size: 11))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

private extension Array {
    subscript(safe index: Int) -> Element? {
        get { indices.contains(index) ? self[index] : nil }
        set {
            guard let newValue = newValue, indices.contains(index) else { return }
            self[index] = newValue
        }
    }
}
