import SwiftUI
import Charts

struct StatsView: View {
    @ObservedObject var viewModel: StatsViewModel
    @State private var selectedPoint: (date: Date, weight: Double)?
    @State private var tooltipPosition: CGPoint = .zero
    @State private var showTooltip = false

    private func findClosestPoint(at location: CGPoint, proxy: ChartProxy) -> (date: Date, weight: Double)? {
        let hitRadius: CGFloat = 24 // pixel radius around point center

        var bestPoint: (date: Date, weight: Double)?
        var bestDistance: CGFloat = .greatestFiniteMagnitude

        for point in viewModel.bodyWeightHistory {
            guard let pointX = proxy.position(forX: point.date),
                  let pointY = proxy.position(forY: point.weight) else { continue }

            let dx = pointX - location.x
            let dy = pointY - location.y
            let distance = sqrt(dx * dx + dy * dy)

            if distance < hitRadius, distance < bestDistance {
                bestDistance = distance
                bestPoint = (point.date, point.weight)
            }
        }
        return bestPoint
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Weekly summary cards
                Text("本周统计")
                    .font(.system(size: 13, weight: .semibold))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 12)

                HStack(spacing: 10) {
                    statCard(
                        title: "训练容量",
                        value: viewModel.weeklyStrengthVolume > 0
                            ? String(format: "%.0f kg", viewModel.weeklyStrengthVolume)
                            : "--",
                        icon: "figure.strengthtraining.traditional"
                    )
                    statCard(
                        title: "有氧时长",
                        value: viewModel.weeklyCardioDuration > 0
                            ? formatDuration(viewModel.weeklyCardioDuration)
                            : "--",
                        icon: "figure.run"
                    )
                    statCard(
                        title: "训练天数",
                        value: "\(viewModel.weeklyWorkoutDays) 天",
                        icon: "calendar"
                    )
                }
                .padding(.horizontal, 12)

                // Weight trend chart
                if !viewModel.bodyWeightHistory.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("体重趋势")
                            .font(.system(size: 13, weight: .semibold))
                            .padding(.horizontal, 12)

                        let weightData = viewModel.bodyWeightHistory

                        ZStack {
                            Chart {
                                ForEach(weightData, id: \.date) { point in
                                    PointMark(
                                        x: .value("日期", point.date),
                                        y: .value("体重", point.weight)
                                    )
                                    .foregroundStyle(Color.accentColor)
                                    .symbolSize(CGSize(width: 36, height: 36))
                                }

                                if let point = selectedPoint {
                                    PointMark(
                                        x: .value("日期", point.date),
                                        y: .value("体重", point.weight)
                                    )
                                    .foregroundStyle(Color.orange)
                                    .symbolSize(CGSize(width: 56, height: 56))
                                }
                            }
                            .chartXAxis {
                                AxisMarks(values: .stride(by: .day)) { value in
                                    AxisValueLabel {
                                        if let date = value.as(Date.self) {
                                            Text(weightAxisLabel(date))
                                                .font(.system(size: 9))
                                        }
                                    }
                                    AxisTick()
                                    AxisGridLine()
                                }
                            }
                            .chartYAxis {
                                AxisMarks { _ in
                                    AxisValueLabel()
                                        .font(.system(size: 8))
                                }
                            }
                            .chartOverlay { proxy in
                                GeometryReader { geo in
                                    Rectangle()
                                        .fill(.clear)
                                        .contentShape(Rectangle())
                                        .onContinuousHover { phase in
                                            switch phase {
                                            case .active(let location):
                                                let found = findClosestPoint(at: location, proxy: proxy)
                                                if found?.date != selectedPoint?.date || found?.weight != selectedPoint?.weight {
                                                    selectedPoint = found
                                                    if let found = found,
                                                       let px = proxy.position(forX: found.date),
                                                       let py = proxy.position(forY: found.weight) {
                                                        tooltipPosition = CGPoint(x: px, y: py)
                                                        showTooltip = true
                                                    } else {
                                                        showTooltip = false
                                                    }
                                                }
                                            case .ended:
                                                selectedPoint = nil
                                                showTooltip = false
                                            }
                                        }
                                }
                            }
                            .frame(height: 150)

                            // Tooltip overlay - outside chart, no layout impact
                            if showTooltip, let point = selectedPoint {
                                tooltipView(for: point)
                                    .position(x: tooltipPosition.x, y: tooltipPosition.y - 36)
                                    .allowsHitTesting(false)
                            }
                        }
                        .padding(.horizontal, 12)
                        .padding(.top, 4)

                        // Trend summary
                        if let first = weightData.last, let last = weightData.first {
                            let diff = last.weight - first.weight
                            HStack(spacing: 4) {
                                Text("从")
                                    .font(.system(size: 11)).foregroundColor(.secondary)
                                Text("\(String(format: "%.1f", first.weight))kg")
                                    .font(.system(size: 11, weight: .medium))
                                Image(systemName: "arrow.right")
                                    .font(.system(size: 9)).foregroundColor(.secondary)
                                Text("\(String(format: "%.1f", last.weight))kg")
                                    .font(.system(size: 11, weight: .medium))
                                Text(diff <= 0 ? "↓\(String(format: "%.1f", abs(diff)))kg" : "↑\(String(format: "%.1f", diff))kg")
                                    .font(.system(size: 11, weight: .medium))
                                    .foregroundColor(diff <= 0 ? .green : .orange)
                            }
                            .padding(.horizontal, 12)
                        }
                    }
                }

                // Weekly frequency chart
                if !viewModel.weeklyFrequency.isEmpty && viewModel.weeklyFrequency.contains(where: { $0.count > 0 }) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("本周训练频率")
                            .font(.system(size: 13, weight: .semibold))
                            .padding(.horizontal, 12)

                        Chart {
                            ForEach(viewModel.weeklyFrequency, id: \.weekday) { item in
                                BarMark(
                                    x: .value("星期", item.weekday),
                                    y: .value("次数", item.count)
                                )
                                .foregroundStyle(Color.accentColor.gradient)
                            }
                        }
                        .chartXAxis {
                            AxisMarks { _ in
                                AxisValueLabel()
                                    .font(.system(size: 10))
                            }
                        }
                        .chartYAxis {
                            AxisMarks { _ in
                                AxisValueLabel()
                                    .font(.system(size: 8))
                            }
                        }
                        .frame(height: 100)
                        .padding(.horizontal, 12)
                    }
                }

                if viewModel.bodyWeightHistory.isEmpty
                    && viewModel.weeklyWorkoutDays == 0 {
                    emptyView
                }
            }
            .padding(.vertical, 12)
        }
    }

    private func statCard(title: String, value: String, icon: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(.accentColor)
            Text(value)
                .font(.system(size: 14, weight: .semibold))
            Text(title)
                .font(.system(size: 10))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(Color.primary.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private func weightAxisLabel(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "M月d日"
        return formatter.string(from: date)
    }

    private func tooltipView(for point: (date: Date, weight: Double)) -> some View {
        VStack(spacing: 2) {
            Text("\(String(format: "%.1f", point.weight)) kg")
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(.primary)
            Text(weightDateLabel(point.date))
                .font(.system(size: 10))
                .foregroundColor(.secondary)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 5))
        .shadow(color: .black.opacity(0.12), radius: 3, y: 1)
    }

    private func weightDateLabel(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "M月d日 HH:mm"
        return formatter.string(from: date)
    }

    private var emptyView: some View {
        VStack(spacing: 12) {
            Image(systemName: "chart.bar.xaxis")
                .font(.system(size: 32))
                .foregroundColor(.secondary.opacity(0.5))
            Text("暂无统计数据")
                .font(.system(size: 13))
                .foregroundColor(.secondary)
            Text("开始记录以查看统计信息")
                .font(.system(size: 11))
                .foregroundColor(.secondary.opacity(0.6))
        }
        .frame(maxWidth: .infinity, maxHeight: 200)
    }
}
