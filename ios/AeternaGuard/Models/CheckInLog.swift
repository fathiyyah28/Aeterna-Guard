import Foundation

struct CheckInLog: Identifiable, Codable {
    var id: UUID = UUID()
    var timestamp: Date
    var status: String // e.g. "Manual Check-in", "Biometric Auto-check"
}
