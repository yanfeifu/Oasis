import SwiftUI

struct DetailWindowView: View {
    @StateObject private var historyVM = HistoryViewModel()
    @StateObject private var statsVM = StatsViewModel()
    @State private var selectedTab = 0

    var body: some View {
        VStack(spacing: 0) {
            Picker("", selection: $selectedTab) {
                Text("历史记录").tag(0)
                Text("统计分析").tag(1)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)

            Divider()

            TabView(selection: $selectedTab) {
                HistoryView(viewModel: historyVM)
                    .tag(0)
                StatsView(viewModel: statsVM)
                    .tag(1)
            }
            .tabViewStyle(.automatic)
        }
        .frame(minWidth: 700, minHeight: 500)
    }
}
