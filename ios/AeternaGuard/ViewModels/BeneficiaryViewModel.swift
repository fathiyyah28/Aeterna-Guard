import Foundation
import Combine

class BeneficiaryViewModel: ObservableObject {
    @Published var beneficiaries: [Beneficiary] = []
    
    private let beneficiaryStorageKey = "aeternaguard.storage.beneficiary"
    
    init() {
        loadBeneficiaries()
    }
    
    func loadBeneficiaries() {
        guard let data = UserDefaults.standard.data(forKey: beneficiaryStorageKey) else {
            self.beneficiaries = []
            return
        }
        do {
            self.beneficiaries = try JSONDecoder().decode([Beneficiary].self, from: data)
        } catch {
            print("Failed to decode beneficiaries: \(error.localizedDescription)")
            self.beneficiaries = []
        }
    }
    
    func addBeneficiary(name: String, email: String, phone: String, relationship: String) {
        let newBeneficiary = Beneficiary(fullName: name, email: email, phone: phone, relationship: relationship)
        beneficiaries.append(newBeneficiary)
        saveBeneficiaries()
    }
    
    func deleteBeneficiary(at offsets: IndexSet) {
        beneficiaries.remove(atOffsets: offsets)
        saveBeneficiaries()
    }
    
    private func saveBeneficiaries() {
        do {
            let data = try JSONEncoder().encode(beneficiaries)
            UserDefaults.standard.set(data, forKey: beneficiaryStorageKey)
        } catch {
            print("Failed to encode beneficiaries: \(error.localizedDescription)")
        }
    }
}
