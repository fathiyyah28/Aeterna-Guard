import Foundation

struct PlaybookItem: Identifiable, Codable {
    var id: UUID = UUID()
    var title: String
    var category: String // e.g. Legal, Finance, Account Closure, Business
    var instructions: String
    var createdAt: Date = Date()
}
