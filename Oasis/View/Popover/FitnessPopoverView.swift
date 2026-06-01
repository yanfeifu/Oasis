import SwiftUI

struct FitnessPopoverView: View {
    @StateObject private var quickRecordVM = QuickRecordViewModel()
    @StateObject private var historyVM = HistoryViewModel()
    @StateObject private var statsVM = StatsViewModel()
    @State private var selectedTab = 0

    var body: some View {
        VStack(spacing: 0) {
            Picker("", selection: $selectedTab) {
                Text("记录").tag(0)
                Text("历史").tag(1)
                Text("统计").tag(2)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)

            Divider()

            TabView(selection: $selectedTab) {
                QuickRecordView(viewModel: quickRecordVM)
                    .tag(0)
                HistoryView(viewModel: historyVM)
                    .tag(1)
                StatsView(viewModel: statsVM)
                    .tag(2)
            }
            .tabViewStyle(.automatic)

            Divider()

            HStack {
                Spacer()
                Button(action: { NSApp.terminate(nil) }) {
                    HStack(spacing: 4) {
                        Image(systemName: "power")
                            .font(.system(size: 11))
                        Text("退出")
                            .font(.system(size: 11))
                    }
                }
                .buttonStyle(.plain)
                .foregroundColor(.secondary)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
            }
        }
        .frame(width: 400, height: 520)
    }
}
