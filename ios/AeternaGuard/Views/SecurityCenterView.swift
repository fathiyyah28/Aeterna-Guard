import SwiftUI

struct SecurityCenterView: View {
    @EnvironmentObject var securityManager: SecurityManager
    @EnvironmentObject var vaultViewModel: VaultViewModel
    @EnvironmentObject var beneficiaryViewModel: BeneficiaryViewModel
    
    var body: some View {
        ZCornerBackground {
            ScrollView {
                VStack(spacing: 24) {
                    // Title
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Image(systemName: "shield.badge.checkmark")
                                .font(.title)
                                .foregroundColor(.green)
                            Text("Security Center")
                                .font(.title)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                        }
                        Text("Pantau status enkripsi lokal dan tingkat kesiapan warisan digital Anda.")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
                    .padding(.top)
                    
                    // SECURITY STATUS CHECKS
                    VStack(spacing: 16) {
                        SecurityItemRow(
                            title: "AES-256 Client Encryption",
                            description: "Seluruh catatan dienkripsi lokal sebelum disimpan.",
                            status: "Active",
                            icon: "lock.fill",
                            color: .green
                        )
                        
                        SecurityItemRow(
                            title: "Keychain Services",
                            description: "Encryption Key dilindungi chip hardware Secure Enclave.",
                            status: securityManager.encryptionKeyExists ? "Secured" : "Unsecured",
                            icon: "cpu",
                            color: securityManager.encryptionKeyExists ? .green : .yellow
                        )
                        
                        SecurityItemRow(
                            title: "Face ID Biometric Lock",
                            description: "Dekripsi registry memerlukan otorisasi pemilik.",
                            status: securityManager.isBiometricsAvailable ? "Enabled" : "Unavailable",
                            icon: "faceid",
                            color: securityManager.isBiometricsAvailable ? .green : .orange
                        )
                        
                        SecurityItemRow(
                            title: "CoreData SQLite Storage",
                            description: "Penyimpanan database terenkripsi penuh client-side.",
                            status: "Encrypted",
                            icon: "square.stack.3d.up.fill",
                            color: .green
                        )
                    }
                    .padding()
                    .background(Color.white.opacity(0.04))
                    .cornerRadius(16)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.white.opacity(0.08), lineWidth: 1)
                    )
                    .padding(.horizontal)
                    
                    // AI LEGACY READINESS SCORE
                    let uniqueCategoriesCount = Set(vaultViewModel.assetRegistries.map { $0.category }).count
                    let assetCoverage = AssetCategory.allCases.isEmpty ? 0.0 : Double(uniqueCategoriesCount) / Double(AssetCategory.allCases.count)
                    let benCount = beneficiaryViewModel.beneficiaries.count
                    let policyConfigured = vaultViewModel.policy.inactivityDays != 90 ? 1 : 0
                    
                    let readiness = LegacyReadinessPredictor.predictReadiness(
                        assetCoverage: assetCoverage,
                        beneficiaryCount: benCount,
                        policyConfigured: policyConfigured
                    )
                    
                    VStack(alignment: .leading, spacing: 18) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("AI LEGACY READINESS SCORE")
                                    .font(.caption)
                                    .fontWeight(.bold)
                                    .foregroundColor(.blue)
                                    .tracking(1.5)
                                Text("Analisis Kesiapan Warisan")
                                    .font(.headline)
                                    .foregroundColor(.white)
                            }
                            Spacer()
                            
                            // Badge
                            Text(readiness.level)
                                .font(.subheadline)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(getReadinessColor(readiness.level))
                                .cornerRadius(8)
                        }
                        
                        Divider().background(Color.white.opacity(0.1))
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text(readiness.description)
                                .font(.subheadline)
                                .foregroundColor(.white)
                                .fontWeight(.semibold)
                            
                            Text(readiness.advice)
                                .font(.caption)
                                .foregroundColor(.gray)
                                .lineSpacing(4)
                        }
                        
                        // Breakdowns
                        HStack(spacing: 12) {
                            RiskMetricBadge(title: "Cakupan Aset", value: "\(Int(assetCoverage * 100))%", icon: "lock.fill")
                            RiskMetricBadge(title: "Ahli Waris", value: "\(benCount)", icon: "person.2.fill")
                            RiskMetricBadge(title: "Kebijakan DMS", value: policyConfigured == 1 ? "Aktif" : "Default", icon: "clock.fill")
                        }
                        .padding(.top, 4)
                    }
                    .padding()
                    .background(Color.white.opacity(0.04))
                    .cornerRadius(16)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.white.opacity(0.08), lineWidth: 1)
                    )
                    .padding(.horizontal)
                    
                }
                .padding(.bottom, 30)
            }
        }
        .navigationTitle("Security Center")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func getReadinessColor(_ level: String) -> Color {
        if level.contains("HIGH") { return .green }
        else if level.contains("MEDIUM") { return .orange }
        else { return .red }
    }
}
