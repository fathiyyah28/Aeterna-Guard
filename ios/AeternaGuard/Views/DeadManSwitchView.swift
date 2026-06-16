import SwiftUI

struct DeadManSwitchView: View {
    @EnvironmentObject var vaultViewModel: VaultViewModel
    
    @State private var selectedInactivity = 90
    @State private var selectedGrace = 7
    @State private var selectedMethod = "Email OTP & SMS Verification"
    
    let inactivityOptions = [30, 60, 90, 180]
    let graceOptions = [3, 7, 14, 30]
    let verificationMethods = ["Email OTP & SMS Verification", "Biometric Identity Release", "Manual Request with Notary Verification"]
    
    var body: some View {
        ZCornerBackground {
            Form {
                Section(header: Text("Kebijakan Inaktivitas").foregroundColor(.gray)) {
                    Picker("Masa Inaktif", selection: $selectedInactivity) {
                        ForEach(inactivityOptions, id: \.self) { day in
                            Text("\(day) Hari").tag(day)
                        }
                    }
                    .foregroundColor(.white)
                    .listRowBackground(Color.white.opacity(0.04))
                }
                
                Section(header: Text("Masa Tenggang (Grace Period)").foregroundColor(.gray), footer: Text("Selama masa tenggang, Aeterna Guard akan berulang kali memverifikasi Anda sebelum melepaskan catatan aset kepada ahli waris.").foregroundColor(.gray)) {
                    Picker("Masa Tenggang", selection: $selectedGrace) {
                        ForEach(graceOptions, id: \.self) { day in
                            Text("\(day) Hari").tag(day)
                        }
                    }
                    .foregroundColor(.white)
                    .listRowBackground(Color.white.opacity(0.04))
                }
                
                Section(header: Text("Saluran Verifikasi").foregroundColor(.gray)) {
                    Picker("Verifikasi", selection: $selectedMethod) {
                        ForEach(verificationMethods, id: \.self) { method in
                            Text(method).tag(method)
                        }
                    }
                    .foregroundColor(.white)
                    .listRowBackground(Color.white.opacity(0.04))
                }
                
                Section(header: Text("Riwayat Check-In Keaktifan").foregroundColor(.gray)) {
                    if vaultViewModel.checkInLogs.isEmpty {
                        Text("Belum ada riwayat check-in.")
                            .foregroundColor(.gray)
                            .font(.caption)
                            .listRowBackground(Color.white.opacity(0.04))
                    } else {
                        ForEach(vaultViewModel.checkInLogs) { log in
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(log.status)
                                        .font(.subheadline)
                                        .foregroundColor(.white)
                                    Text(formatDate(log.timestamp))
                                        .font(.caption2)
                                        .foregroundColor(.gray)
                                }
                                Spacer()
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.green)
                            }
                            .listRowBackground(Color.white.opacity(0.04))
                        }
                    }
                }
            }
            .navigationTitle("Emergency Policy Settings")
            .onAppear {
                selectedInactivity = vaultViewModel.policy.inactivityDays
                selectedGrace = vaultViewModel.policy.gracePeriodDays
                selectedMethod = vaultViewModel.policy.verificationMethod
            }
            .onDisappear {
                vaultViewModel.updatePolicy(inactivityDays: selectedInactivity, gracePeriodDays: selectedGrace, method: selectedMethod)
            }
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMM yyyy, HH:mm"
        return formatter.string(from: date)
    }
}
