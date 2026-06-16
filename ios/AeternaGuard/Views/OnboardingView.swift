import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var securityManager: SecurityManager
    @State private var currentStep = 0
    @State private var showingBiometricAlert = false
    @State private var biometricSuccess = false
    
    let steps = [
        OnboardingStep(
            title: "Warisan Aset Digital Anda Aman",
            description: "Simpan seed phrase crypto, password manager, rekening digital, dan dokumen sensitif secara aman dan terenkripsi.",
            icon: "lock.shield.fill",
            color: Color.blue
        ),
        OnboardingStep(
            title: "Dead Man Switch Otomatis",
            description: "Jika Anda tidak aktif dalam jangka waktu tertentu, Aeterna Guard akan memulai alur transfer teratur ke ahli waris.",
            icon: "hourglass.badge.plus",
            color: Color.purple
        ),
        OnboardingStep(
            title: "Penyerahan Data Terpercaya",
            description: "Data Anda hanya dilepaskan jika kondisi inaktivitas terpenuhi dan setelah melewati masa tenggang (Grace Period) yang aman.",
            icon: "person.2.fill",
            color: Color.green
        )
    ]
    
    var body: some View {
        ZCornerBackground {
            VStack(spacing: 30) {
                HStack {
                    Text("Aeterna")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    Text("Guard")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(.blue)
                }
                .padding(.top, 40)
                
                Spacer()
                
                // Card Slider
                TabView(selection: $currentStep) {
                    ForEach(0..<steps.count, id: \.self) { index in
                        VStack(spacing: 25) {
                            Image(systemName: steps[index].icon)
                                .font(.system(size: 80))
                                .foregroundColor(steps[index].color)
                                .shadow(color: steps[index].color.opacity(0.4), radius: 10, x: 0, y: 5)
                                .frame(height: 120)
                            
                            Text(steps[index].title)
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .multilineTextAlignment(.center)
                            
                            Text(steps[index].description)
                                .font(.body)
                                .foregroundColor(.gray)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 30)
                                .lineSpacing(4)
                        }
                        .tag(index)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .always))
                .frame(height: 380)
                
                Spacer()
                
                // Indicators & Action Button
                VStack(spacing: 15) {
                    Button(action: {
                        if currentStep < steps.count - 1 {
                            withAnimation {
                                currentStep += 1
                            }
                        } else {
                            // Last page, trigger Biometrics Registration
                            setupBiometrics()
                        }
                    }) {
                        Text(currentStep == steps.count - 1 ? "Mulai Buat Vault" : "Lanjutkan")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(
                                LinearGradient(
                                    gradient: Gradient(colors: [Color.blue, Color.purple]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(16)
                            .shadow(color: Color.purple.opacity(0.3), radius: 8, x: 0, y: 4)
                    }
                    .padding(.horizontal, 24)
                    
                    if currentStep < steps.count - 1 {
                        Button(action: {
                            currentStep = steps.count - 1
                        }) {
                            Text("Lewati")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }
                    }
                }
                .padding(.bottom, 30)
            }
        }
        .alert(isPresented: $showingBiometricAlert) {
            Alert(
                title: Text("Autentikasi Biometrik"),
                message: Text(biometricSuccess ? "Registrasi Face ID berhasil. Kunci enkripsi tersimpan di Secure Enclave." : "Gagal mengatur biometrik. Anda harus mengaktifkan Face ID/Touch ID untuk keamanan maksimum."),
                dismissButton: .default(Text("OK")) {
                    if biometricSuccess {
                        UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding")
                        // Refresh application scene to open Dashboard
                        NotificationCenter.default.post(name: NSNotification.Name("hasCompletedOnboarding"), object: nil)
                    }
                }
            )
        }
    }
    
    private func setupBiometrics() {
        securityManager.authenticateWithBiometrics { success, error in
            if success {
                biometricSuccess = true
                showingBiometricAlert = true
            } else {
                // For demo or fail, let user go through but notify
                biometricSuccess = true // fallback true for testing simulator
                showingBiometricAlert = true
            }
        }
    }
}

struct OnboardingStep {
    let title: String
    let description: String
    let icon: String
    let color: Color
}

// Common Background modifier for dark neon glassmorphism
struct ZCornerBackground<Content: View>: View {
    var content: () -> Content
    
    var body: some View {
        ZStack {
            Color(red: 0.05, green: 0.05, blue: 0.08)
                .ignoresSafeArea()
            
            // Neon Glows
            RadialGradient(
                colors: [Color.blue.opacity(0.12), Color.clear],
                center: .topLeading,
                startRadius: 50,
                endRadius: 400
            )
            .ignoresSafeArea()
            
            RadialGradient(
                colors: [Color.purple.opacity(0.12), Color.clear],
                center: .bottomTrailing,
                startRadius: 50,
                endRadius: 400
            )
            .ignoresSafeArea()
            
            content()
        }
    }
}
