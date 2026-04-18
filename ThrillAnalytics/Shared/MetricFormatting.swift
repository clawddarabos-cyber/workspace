import Foundation

enum MetricFormatting {
    static func speedString(from metersPerSecond: Double) -> String {
        let kilometersPerHour = metersPerSecond * 3.6
        return String(format: "%.1f km/h", kilometersPerHour)
    }

    static func gForceString(from estimatedGs: Double) -> String {
        String(format: "%.2f g", estimatedGs)
    }

    static func durationString(from seconds: TimeInterval) -> String {
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.minute, .second]
        formatter.zeroFormattingBehavior = [.pad]
        return formatter.string(from: seconds) ?? "00:00"
    }
}
