import Foundation

struct Beneficiary: Identifiable, Codable {
    var id: UUID = UUID()
    var fullName: String
    var email: String
    var phone: String
    var relationship: String
    var verificationStatus: String = "Unverified" // e.g. "Unverified", "Pending Verification", "Verified"
}
