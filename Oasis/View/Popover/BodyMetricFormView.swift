import SwiftUI

struct BodyMetricFormView: View {
    @ObservedObject var viewModel: QuickRecordViewModel

    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 6) {
                Text("体重")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
                    .frame(width: 50, alignment: .leading)

                TextField("如 72.5", text: $viewModel.bodyWeight)
                    .textFieldStyle(.roundedBorder)
                    .font(.system(size: 13))

                Text("kg")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
            }

            HStack(spacing: 6) {
                Text("体脂率")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
                    .frame(width: 50, alignment: .leading)

                TextField("如 15（可选）", text: $viewModel.bodyFatPercentage)
                    .textFieldStyle(.roundedBorder)
                    .font(.system(size: 13))

                Text("%")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
            }
        }
        .padding(.horizontal, 12)
    }
}
