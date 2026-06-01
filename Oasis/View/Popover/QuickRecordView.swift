import SwiftUI

struct QuickRecordView: View {
    @ObservedObject var viewModel: QuickRecordViewModel
    @State private var showSavedToast = false

    var body: some View {
        VStack(spacing: 0) {
            // Sub-type picker
            Picker("记录类型", selection: $viewModel.selectedType) {
                ForEach(RecordType.allCases) { type in
                    Text(type.rawValue).tag(type)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)

            Divider()

            // Form content
            ScrollView {
                VStack(spacing: 12) {
                    formContent
                        .padding(.top, 12)

                    Divider()
                        .padding(.horizontal, 12)

                    // Date and notes
                    VStack(spacing: 8) {
                        DatePicker("记录时间", selection: $viewModel.recordDate)
                            .font(.system(size: 12))
                            .labelsHidden()
                            .datePickerStyle(.compact)

                        TextField("备注（可选）", text: $viewModel.recordNotes)
                            .textFieldStyle(.roundedBorder)
                            .font(.system(size: 12))
                    }
                    .padding(.horizontal, 12)

                    // Save button
                    Button(action: {
                        if viewModel.save() {
                            showSavedToast = true
                            viewModel.resetForm()
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                showSavedToast = false
                            }
                        }
                    }) {
                        Text("保存记录")
                            .font(.system(size: 13, weight: .medium))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                    }
                    .buttonStyle(.borderedProminent)
                    .padding(.horizontal, 12)

                    if showSavedToast {
                        Text("已保存")
                            .font(.system(size: 12))
                            .foregroundColor(.green)
                            .transition(.opacity)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var formContent: some View {
        switch viewModel.selectedType {
        case .strength:
            StrengthFormView(viewModel: viewModel)
        case .cardio:
            CardioFormView(viewModel: viewModel)
        case .metric:
            BodyMetricFormView(viewModel: viewModel)
        }
    }
}
