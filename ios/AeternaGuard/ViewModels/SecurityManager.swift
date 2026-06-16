import Foundation
import LocalAuthentication
import CryptoKit
import Security

class SecurityManager: ObservableObject {
    @Published var isAuthenticated = false
    @Published var isBiometricsAvailable = false
    @Published var biometryType: LABiometryType = .none
    @Published var encryptionKeyExists = false
    
    private let keyTag = "com.aeternaguard.vaultkey"
    
    init() {
        checkBiometricsAvailability()
        checkOrCreateEncryptionKey()
    }
    
    // MARK: - Biometric Authentication
    func checkBiometricsAvailability() {
        let context = LAContext()
        var error: NSError?
        
        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            isBiometricsAvailable = true
            biometryType = context.biometryType
        } else {
            isBiometricsAvailable = false
            biometryType = .none
        }
    }
    
    func authenticateWithBiometrics(completion: @escaping (Bool, String?) -> Void) {
        let context = LAContext()
        let reason = "Otorisasi Face ID / Touch ID diperlukan untuk mendekripsi Brankas Anda."
        
        context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason) { success, error in
            DispatchQueue.main.async {
                if success {
                    self.isAuthenticated = true
                    completion(true, nil)
                } else {
                    let errorMessage = error?.localizedDescription ?? "Autentikasi gagal."
                    self.isAuthenticated = false
                    completion(false, errorMessage)
                }
            }
        }
    }
    
    func lockVault() {
        self.isAuthenticated = false
    }
    
    // MARK: - Keychain Operations
    private func checkOrCreateEncryptionKey() {
        if retrieveKeyFromKeychain() != nil {
            encryptionKeyExists = true
        } else {
            // Create a new key and save to Keychain
            let newKey = SymmetricKey(size: .bits256)
            let success = saveKeyToKeychain(newKey)
            encryptionKeyExists = success
        }
    }
    
    private func saveKeyToKeychain(_ key: SymmetricKey) -> Bool {
        let keyData = key.withUnsafeBytes { Data($0) }
        
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: keyTag,
            kSecValueData as String: keyData,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        ]
        
        // Delete any existing items first
        SecItemDelete(query as CFDictionary)
        
        let status = SecItemAdd(query as CFDictionary, nil)
        return status == errSecSuccess
    }
    
    private func retrieveKeyFromKeychain() -> SymmetricKey? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: keyTag,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var dataTypeRef: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &dataTypeRef)
        
        if status == errSecSuccess, let data = dataTypeRef as? Data {
            return SymmetricKey(data: data)
        }
        return nil
    }
    
    // MARK: - AES-256 Encryption & Decryption (CryptoKit)
    func encrypt(plaintext: String) -> String? {
        guard let key = retrieveKeyFromKeychain() else { return nil }
        guard let data = plaintext.data(using: .utf8) else { return nil }
        
        do {
            // Encrypt using AES-GCM
            let sealedBox = try AES.GCM.seal(data, using: key)
            return sealedBox.combined?.base64EncodedString()
        } catch {
            print("Encryption error: \(error.localizedDescription)")
            return nil
        }
    }
    
    func decrypt(ciphertextBase64: String) -> String? {
        guard let key = retrieveKeyFromKeychain() else { return nil }
        guard let combinedData = Data(base64Encoded: ciphertextBase64) else { return nil }
        
        do {
            let sealedBox = try AES.GCM.SealedBox(combined: combinedData)
            let decryptedData = try AES.GCM.open(sealedBox, using: key)
            return String(data: decryptedData, encoding: .utf8)
        } catch {
            print("Decryption error: \(error.localizedDescription)")
            return nil
        }
    }
}
