import SwiftUI

struct CardioFormView: View {
    @ObservedObject var viewModel: QuickRecordViewModel

    var body: some View {
        VStack(spacing: 10) {
            Picker("有氧类型", selection: $viewModel.cardioType) {
                ForEach(CardioType.allCases) { type in
                    Text(type.rawValue).tag(type)
                }
            }
            .pickerStyle(.menu)
            .frame(maxWidth: .infinity, alignment: .leading)

            HStack(spacing: 12) {
                labeledField(label: "时长", suffix: "分钟", text: $viewModel.cardioDuration, placeholder: "如 30")
                labeledField(label: "距离", suffix: "公里", text: $viewModel.cardioDistance, placeholder: "如 5")
            }

            HStack(spacing: 6) {
                Text("消耗")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
                    .frame(width: 30, alignment: .leading)

                if viewModel.estimatedCalories.isEmpty {
                    Text("输入时长后自动计算")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary.opacity(0.5))
                } else {
                    Text("~\(viewModel.estimatedCalories)")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.primary)
                }

                Text("千卡")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)

                Spacer()

                if !viewModel.estimatedCalories.isEmpty {
                    Text("(自动估算)")
                        .font(.system(size: 10))
                        .foregroundColor(.secondary.opacity(0.5))
                }
            }
        }
        .padding(.horizontal, 12)
    }

    private func labeledField(label: String, suffix: String, text: Binding<String>, placeholder: String) -> some View {
        HStack(spacing: 6) {
            Text(label)
                .font(.system(size: 12))
                .foregroundColor(.secondary)
                .frame(width: 30, alignment: .leading)

            TextField(placeholder, text: text)
                .textFieldStyle(.roundedBorder)
                .font(.system(size: 13))

            Text(suffix)
                .font(.system(size: 12))
                .foregroundColor(.secondary)
        }
    }
}
