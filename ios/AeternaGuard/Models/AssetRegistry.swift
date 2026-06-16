import Foundation

enum AssetCategory: String, Codable, CaseIterable {
    case banking = "Banking"
    case investment = "Investment"
    case crypto = "Crypto"
    case insurance = "Insurance"
    case business = "Business Assets"
    case intellectualProperty = "Intellectual Property"
    case digitalServices = "Digital Services"
    
    var icon: String {
        switch self {
        case .banking: return "creditcard.fill"
        case .investment: return "chart.line.uptrend.xyaxis"
        case .crypto: return "bitcoinsign.circle.fill"
        case .insurance: return "heart.text.square.fill"
        case .business: return "briefcase.fill"
        case .intellectualProperty: return "doc.text.fill"
        case .digitalServices: return "globe"
        }
    }
}

struct AssetRegistry: Identifiable, Codable {
    var id: UUID = UUID()
    var assetName: String
    var category: AssetCategory
    var encryptedNotes: String // AES-256 base64 string
    var createdAt: Date = Date()
}
