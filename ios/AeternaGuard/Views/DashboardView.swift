import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var securityManager: SecurityManager
    @EnvironmentObject var vaultViewModel: VaultViewModel
    @EnvironmentObject var beneficiaryViewModel: BeneficiaryViewModel
    
    @State private var showingAddAsset = false
    @State private var selectedDecryptedItem: String? = nil
    @State private var selectedItemName: String = ""
    @State private var showingDecryptionAlert = false
    @State private var decryptionError: String? = nil
    
    var body: some View {
        ZCornerBackground {
            ScrollView {
                VStack(spacing: 24) {
                    
                    // HEADER
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("AETERNA GUARD")
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundColor(.blue)
                                .tracking(2)
                            Text("Inheritance Dashboard")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                        }
                        Spacer()
                        
                        NavigationLink(destination: SecurityCenterView()
                            .environmentObject(securityManager)
                            .environmentObject(vaultViewModel)
                            .environmentObject(beneficiaryViewModel)) {
                            Image(systemName: "shield.lefthalf.filled")
                                .font(.title3)
                                .foregroundColor(.green)
                                .frame(width: 44, height: 44)
                                .background(Color.green.opacity(0.15))
                                .clipShape(Circle())
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top)
                    
                    // DMS AGENT CARD
                    VStack(spacing: 16) {
                        HStack {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Dead Man's Switch Agent")
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                                
                                HStack(alignment: .firstTextBaseline) {
                                    Text("\(vaultViewModel.daysUntilTrigger)")
                                        .font(.system(size: 40, weight: .bold, design: .rounded))
                                        .foregroundColor(vaultViewModel.daysUntilTrigger < 10 ? .red : .white)
                                    Text("Hari Tersisa")
                                        .font(.headline)
                                        .foregroundColor(.gray)
                                }
                            }
                            Spacer()
                            
                            // Circular Progress
                            ZStack {
                                Circle()
                                    .stroke(Color.gray.opacity(0.2), lineWidth: 8)
                                    .frame(width: 70, height: 70)
                                
                                Circle()
                                    .trim(from: 0.0, to: CGFloat(vaultViewModel.daysUntilTrigger) / CGFloat(vaultViewModel.policy.inactivityDays))
                                    .stroke(
                                        LinearGradient(
                                            gradient: Gradient(colors: [Color.green, Color.blue]),
                                            startPoint: .top,
                                            endPoint: .bottom
                                        ),
                                        style: StrokeStyle(lineWidth: 8, lineCap: .round)
                                    )
                                    .frame(width: 70, height: 70)
                                    .rotationEffect(Angle(degrees: -90))
                                
                                Text("\(Int((Double(vaultViewModel.daysUntilTrigger) / Double(vaultViewModel.policy.inactivityDays)) * 100))%")
                                    .font(.caption2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                            }
                        }
                        
                        Divider().background(Color.white.opacity(0.1))
                        
                        HStack {
                            Text("Last Active Check-in: \(formatDate(vaultViewModel.lastCheckInDate))")
                                .font(.caption)
                                .foregroundColor(.gray)
                            Spacer()
                            
                            Button(action: {
                                vaultViewModel.performCheckIn()
                            }) {
                                HStack(spacing: 6) {
                                    Image(systemName: "checkmark.shield.fill")
                                    Text("Check-In")
                                }
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundColor(.black)
                                .padding(.vertical, 8)
                                .padding(.horizontal, 14)
                                .background(Color.green)
                                .cornerRadius(8)
                            }
                        }
                    }
                    .padding()
                    .background(Color.white.opacity(0.04))
                    .cornerRadius(16)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.white.opacity(0.08), lineWidth: 1)
                    )
                    .padding(.horizontal)
                    
                    // AI LEGACY READINESS SCORE BLOCK
                    let uniqueCategoriesCount = Set(vaultViewModel.assetRegistries.map { $0.category }).count
                    let assetCoverage = AssetCategory.allCases.isEmpty ? 0.0 : Double(uniqueCategoriesCount) / Double(AssetCategory.allCases.count)
                    let benCount = beneficiaryViewModel.beneficiaries.count
                    let policyConfigured = vaultViewModel.policy.inactivityDays != 90 ? 1 : 0
                    let readiness = LegacyReadinessPredictor.predictReadiness(assetCoverage: assetCoverage, beneficiaryCount: benCount, policyConfigured: policyConfigured)
                    
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("AI Legacy Readiness:")
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundColor(.blue)
                                .tracking(1)
                            Spacer()
                            Text(readiness.level)
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(readiness.level.contains("HIGH") ? Color.green : (readiness.level.contains("MEDIUM") ? Color.orange : Color.red))
                                .cornerRadius(6)
                        }
                        Text(readiness.description)
                            .font(.subheadline)
                            .foregroundColor(.white)
                            .fontWeight(.semibold)
                    }
                    .padding()
                    .background(Color.white.opacity(0.04))
                    .cornerRadius(14)
                    .padding(.horizontal)
                    
                    // QUICK MENU ROW (3 Columns: Beneficiary, Policy, Playbook)
                    HStack(spacing: 12) {
                        NavigationLink(destination: BeneficiaryView().environmentObject(beneficiaryViewModel)) {
                            QuickMenuCard(title: "Ahli Waris", count: "\(beneficiaryViewModel.beneficiaries.count)", icon: "person.2.fill", color: .purple)
                        }
                        
                        NavigationLink(destination: DeadManSwitchView().environmentObject(vaultViewModel)) {
                            QuickMenuCard(title: "Kebijakan", count: "\(vaultViewModel.policy.inactivityDays) Hari", icon: "timer", color: .orange)
                        }
                        
                        NavigationLink(destination: LegacyPlaybookView().environmentObject(vaultViewModel)) {
                            QuickMenuCard(title: "Playbook", count: "\(vaultViewModel.playbookItems.count) Tugas", icon: "doc.plaintext.fill", color: .blue)
                        }
                    }
                    .padding(.horizontal)
                    
                    // REGISTERED ASSETS LIST
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Text("Digital Asset Registry")
                                .font(.headline)
                                .foregroundColor(.white)
                            Spacer()
                            
                            Button(action: { showingAddAsset = true }) {
                                HStack(spacing: 4) {
                                    Image(systemName: "plus.circle.fill")
                                    Text("Tambah Aset")
                                }
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundColor(.blue)
                            }
                        }
                        .padding(.horizontal)
                        
                        if vaultViewModel.assetRegistries.isEmpty {
                            VStack(spacing: 12) {
                                Image(systemName: "list.clipboard")
                                    .font(.system(size: 40))
                                    .foregroundColor(.gray.opacity(0.6))
                                Text("Registrasi Aset Kosong")
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                                Text("Dokumentasikan lokasi bank, crypto wallet, asuransi, atau server tanpa menuliskan password.")
                                    .font(.caption2)
                                    .foregroundColor(.gray.opacity(0.6))
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal, 40)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 30)
                            .background(Color.white.opacity(0.02))
                            .cornerRadius(16)
                            .padding(.horizontal)
                        } else {
                            VStack(spacing: 10) {
                                ForEach(vaultViewModel.assetRegistries) { asset in
                                    HStack {
                                        Image(systemName: asset.category.icon)
                                            .font(.title3)
                                            .foregroundColor(.blue)
                                            .frame(width: 38, height: 38)
                                            .background(Color.blue.opacity(0.12))
                                            .cornerRadius(8)
                                        
                                        VStack(alignment: .leading, spacing: 3) {
                                            Text(asset.assetName)
                                                .font(.body)
                                                .fontWeight(.semibold)
                                                .foregroundColor(.white)
                                            Text(asset.category.rawValue)
                                                .font(.caption2)
                                                .foregroundColor(.gray)
                                        }
                                        Spacer()
                                        
                                        Button(action: {
                                            attemptDecrypt(asset)
                                        }) {
                                            Image(systemName: "eye.fill")
                                                .foregroundColor(.gray)
                                                .padding(8)
                                                .background(Color.white.opacity(0.06))
                                                .cornerRadius(6)
                                        }
                                    }
                                    .padding()
                                    .background(Color.white.opacity(0.03))
                                    .cornerRadius(12)
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                }
                .padding(.bottom, 30)
            }
        }
        .sheet(isPresented: $showingAddAsset) {
            AddSecretView()
                .environmentObject(vaultViewModel)
                .environmentObject(securityManager)
        }
        .alert(isPresented: $showingDecryptionAlert) {
            if let decrypted = selectedDecryptedItem {
                return Alert(
                    title: Text(selectedItemName),
                    message: Text("Panduan Pemulihan Aset:\n\n\(decrypted)"),
                    primaryButton: .default(Text("Salin")) {
                        UIPasteboard.general.string = decrypted
                    },
                    secondaryButton: .cancel(Text("Tutup"))
                )
            } else {
                return Alert(
                    title: Text("Autentikasi Diperlukan"),
                    message: Text(decryptionError ?? "Gagal mendekripsi data."),
                    dismissButton: .default(Text("OK"))
                )
            }
        }
    }
    
    private func attemptDecrypt(_ asset: AssetRegistry) {
        selectedItemName = asset.assetName
        securityManager.authenticateWithBiometrics { success, error in
            if success {
                if let decrypted = vaultViewModel.decryptNotes(asset, securityManager: securityManager) {
                    selectedDecryptedItem = decrypted
                    showingDecryptionAlert = true
                } else {
                    decryptionError = "Gagal mendekripsi notes (Kunci Keychain tidak cocok)."
                    selectedDecryptedItem = nil
                    showingDecryptionAlert = true
                }
            } else {
                decryptionError = error ?? "Batal mendekripsi."
                selectedDecryptedItem = nil
                showingDecryptionAlert = true
            }
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMM yyyy, HH:mm"
        return formatter.string(from: date)
    }
}
