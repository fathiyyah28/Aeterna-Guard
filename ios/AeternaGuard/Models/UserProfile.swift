import Foundation

struct UserProfile: Identifiable, Codable {
    var id: UUID = UUID()
    var fullName: String
    var email: String
    var createdAt: Date = Date()
}
