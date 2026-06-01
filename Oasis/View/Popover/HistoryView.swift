import SwiftUI

struct HistoryView: View {
    @ObservedObject var viewModel: HistoryViewModel

    var body: some View {
        VStack(spacing: 0) {
            // Search bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                    .font(.system(size: 12))
                TextField("搜索记录...", text: $viewModel.searchText)
                    .textFieldStyle(.plain)
                    .font(.system(size: 13))
                if !viewModel.searchText.isEmpty {
                    Button(action: { viewModel.searchText = "" }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.secondary)
                            .font(.system(size: 12))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)

            Divider()

            // Filter
            HStack(spacing: 0) {
                filterButton("全部", type: nil)
                ForEach(RecordType.allCases) { type in
                    filterButton(type.rawValue, type: type)
                }
            }
            .padding(.vertical, 6)

            Divider()

            // List
            if viewModel.filteredRecords.isEmpty {
                emptyView
            } else {
                ScrollView {
                    LazyVStack(spacing: 0, pinnedViews: [.sectionHeaders]) {
                        ForEach(viewModel.groupedRecords, id: \.dateLabel) { group in
                            Section {
                                ForEach(group.records) { record in
                                    HistoryRowView(record: record) {
                                        viewModel.deleteRecord($0)
                                    }
                                    Divider()
                                        .padding(.leading, 40)
                                }
                            } header: {
                                HStack {
                                    Text(group.dateLabel)
                                        .font(.system(size: 11, weight: .medium))
                                        .foregroundColor(.secondary)
                                    Spacer()
                                    Text("\(group.records.count) 条")
                                        .font(.system(size: 10))
                                        .foregroundColor(.secondary.opacity(0.6))
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 4)
                                .background(.regularMaterial)
                            }
                        }
                    }
                }
            }

            // Bottom bar
            Divider()
            HStack {
                Text("\(viewModel.filteredRecords.count) 条记录")
                    .font(.system(size: 10))
                    .foregroundColor(.secondary)
                Spacer()
                Button(action: { StatusBarController.shared.openDetailWindow() }) {
                    HStack(spacing: 4) {
                        Image(systemName: "rectangle.expand.vertical")
                            .font(.system(size: 10))
                        Text("详细")
                            .font(.system(size: 10))
                    }
                }
                .buttonStyle(.plain)
                .foregroundColor(.secondary)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
        }
    }

    private func filterButton(_ label: String, type: RecordType?) -> some View {
        Button(action: { viewModel.filterType = type }) {
            Text(label)
                .font(.system(size: 11, weight: viewModel.filterType == type ? .medium : .regular))
                .foregroundColor(viewModel.filterType == type ? .white : .secondary)
                .padding(.horizontal, 10)
                .padding(.vertical, 3)
                .background(
                    viewModel.filterType == type
                        ? Color.accentColor
                        : Color.clear
                )
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    private var emptyView: some View {
        VStack(spacing: 12) {
            Image(systemName: "tray")
                .font(.system(size: 28))
                .foregroundColor(.secondary.opacity(0.5))
            Text("暂无健身记录")
                .font(.system(size: 13))
                .foregroundColor(.secondary)
            Text("开始记录你的第一次训练吧")
                .font(.system(size: 11))
                .foregroundColor(.secondary.opacity(0.6))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
