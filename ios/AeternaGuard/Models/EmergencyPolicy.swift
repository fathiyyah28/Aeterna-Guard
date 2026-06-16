import Foundation

struct EmergencyPolicy: Identifiable, Codable {
    var id: UUID = UUID()
    var inactivityDays: Int = 90
    var gracePeriodDays: Int = 7
    var verificationMethod: String = "Email OTP & SMS Verification"
}
