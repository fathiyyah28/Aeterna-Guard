import Foundation
import Combine

class VaultViewModel: ObservableObject {
    @Published var userProfile: UserProfile?
    @Published var assetRegistries: [AssetRegistry] = []
    @Published var checkInLogs: [CheckInLog] = []
    @Published var playbookItems: [PlaybookItem] = []
    @Published var policy: EmergencyPolicy = EmergencyPolicy()
    @Published var lastCheckInDate: Date = Date()
    
    private let profileKey = "aeternaguard.storage.profile"
    private let assetsKey = "aeternaguard.storage.assets"
    private let logsKey = "aeternaguard.storage.logs"
    private let playbookKey = "aeternaguard.storage.playbook"
    private let policyKey = "aeternaguard.storage.policy"
    private let lastCheckKey = "aeternaguard.storage.lastcheckin"
    
    init() {
        loadProfile()
        loadAssets()
        loadLogs()
        loadPlaybook()
        loadPolicy()
        
        // Seed first check-in log if empty
        if checkInLogs.isEmpty {
            performCheckIn(status: "Registrasi Awal")
        }
    }
    
    // MARK: - User Profile Operations
    func setupProfile(name: String, email: String) {
        let profile = UserProfile(fullName: name, email: email)
        self.userProfile = profile
        if let encoded = try? JSONEncoder().encode(profile) {
            UserDefaults.standard.set(encoded, forKey: profileKey)
        }
    }
    
    private func loadProfile() {
        if let data = UserDefaults.standard.data(forKey: profileKey),
           let profile = try? JSONDecoder().decode(UserProfile.self, from: data) {
            self.userProfile = profile
        } else {
            // Seed a demo profile if none exists
            setupProfile(name: "Aris Sitorus", email: "aris.sitorus@example.com")
        }
    }
    
    // MARK: - Asset Registry Operations
    func addAsset(name: String, category: AssetCategory, plaintextNotes: String, securityManager: SecurityManager) -> Bool {
        guard let encrypted = securityManager.encrypt(plaintext: plaintextNotes) else {
            return false
        }
        
        let newAsset = AssetRegistry(assetName: name, category: category, encryptedNotes: encrypted)
        assetRegistries.append(newAsset)
        saveAssets()
        return true
    }
    
    func deleteAsset(at offsets: IndexSet) {
        assetRegistries.remove(atOffsets: offsets)
        saveAssets()
    }
    
    private func saveAssets() {
        if let encoded = try? JSONEncoder().encode(assetRegistries) {
            UserDefaults.standard.set(encoded, forKey: assetsKey)
        }
    }
    
    private func loadAssets() {
        if let data = UserDefaults.standard.data(forKey: assetsKey),
           let list = try? JSONDecoder().decode([AssetRegistry].self, from: data) {
            self.assetRegistries = list
        } else {
            // Seed demo registry items matching Aris Sitorus's portfolio
            self.assetRegistries = []
        }
    }
    
    func decryptNotes(_ asset: AssetRegistry, securityManager: SecurityManager) -> String? {
        return securityManager.decrypt(ciphertextBase64: asset.encryptedNotes)
    }
    
    // MARK: - Policy Operations
    func updatePolicy(inactivityDays: Int, gracePeriodDays: Int, method: String) {
        let newPolicy = EmergencyPolicy(inactivityDays: inactivityDays, gracePeriodDays: gracePeriodDays, verificationMethod: method)
        self.policy = newPolicy
        if let encoded = try? JSONEncoder().encode(newPolicy) {
            UserDefaults.standard.set(encoded, forKey: policyKey)
        }
    }
    
    private func loadPolicy() {
        if let data = UserDefaults.standard.data(forKey: policyKey),
           let pol = try? JSONDecoder().decode(EmergencyPolicy.self, from: data) {
            self.policy = pol
        }
    }
    
    // MARK: - Playbook Operations
    func addPlaybookItem(title: String, category: String, instructions: String) {
        let newItem = PlaybookItem(title: title, category: category, instructions: instructions)
        playbookItems.append(newItem)
        savePlaybook()
    }
    
    func deletePlaybookItem(at offsets: IndexSet) {
        playbookItems.remove(atOffsets: offsets)
        savePlaybook()
    }
    
    private func savePlaybook() {
        if let encoded = try? JSONEncoder().encode(playbookItems) {
            UserDefaults.standard.set(encoded, forKey: playbookKey)
        }
    }
    
    private func loadPlaybook() {
        if let data = UserDefaults.standard.data(forKey: playbookKey),
           let list = try? JSONDecoder().decode([PlaybookItem].self, from: data) {
            self.playbookItems = list
        } else {
            // Seed basic fallback playbook tasks
            addPlaybookItem(title: "Hubungi Pengacara Hukum Keluarga", category: "Legal", instructions: "Hubungi Kantor Hukum Siregar & Partners di +62 21-555-987. Dokumen wasiat ada di laci meja kerja utama.")
            addPlaybookItem(title: "Tutup Akun Langganan SaaS", category: "Account Closure", instructions: "Hentikan penagihan kartu kredit untuk AWS, GitHub, Netflix, dan Spotify. Detail email login ada di catatan Asset Registry.")
        }
    }
    
    // MARK: - Check-In Operations
    func performCheckIn(status: String = "Manual App Check-in") {
        let now = Date()
        self.lastCheckInDate = now
        UserDefaults.standard.set(now, forKey: lastCheckKey)
        
        let newLog = CheckInLog(timestamp: now, status: status)
        checkInLogs.insert(newLog, at: 0)
        
        if checkInLogs.count > 20 {
            checkInLogs = Array(checkInLogs.prefix(20))
        }
        saveLogs()
    }
    
    private func saveLogs() {
        if let encoded = try? JSONEncoder().encode(checkInLogs) {
            UserDefaults.standard.set(encoded, forKey: logsKey)
        }
    }
    
    private func loadLogs() {
        if let data = UserDefaults.standard.data(forKey: logsKey),
           let logs = try? JSONDecoder().decode([CheckInLog].self, from: data) {
            self.checkInLogs = logs
        }
        if let lastCheck = UserDefaults.standard.object(forKey: lastCheckKey) as? Date {
            self.lastCheckInDate = lastCheck
        } else {
            self.lastCheckInDate = Date()
        }
    }
    
    var daysUntilTrigger: Int {
        let calendar = Calendar.current
        let expirationDate = calendar.date(byAdding: .day, value: policy.inactivityDays, to: lastCheckInDate) ?? Date()
        let components = calendar.dateComponents([.day], from: Date(), to: expirationDate)
        return max(0, components.day ?? 0)
    }
}
