import Foundation

func formatWeight(_ weight: Double) -> String {
    if weight == 0 { return "自重" }
    return String(format: "%.1fkg", weight)
}

func formatSetsReps(sets: Int16, reps: Int16, weight: Double) -> String {
    if weight == 0 {
        return "\(sets)×\(reps)"
    }
    return "\(sets)×\(reps)×\(String(format: "%.1f", weight))kg"
}

func formatDuration(_ minutes: Double) -> String {
    if minutes < 60 {
        return String(format: "%.0f分钟", minutes)
    }
    let hours = Int(minutes) / 60
    let mins = Int(minutes) % 60
    if mins == 0 {
        return "\(hours)小时"
    }
    return "\(hours)小时\(mins)分钟"
}

func formatDistance(_ km: Double) -> String {
    String(format: "%.1f公里", km)
}

func formatCalories(_ cal: Int32) -> String {
    "\(cal)千卡"
}
