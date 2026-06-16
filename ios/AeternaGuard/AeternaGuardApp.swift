import SwiftUI

@main
struct AeternaGuardApp: App {
    // Shared state managers
    @StateObject private var securityManager = SecurityManager()
    @StateObject private var vaultViewModel = VaultViewModel()
    @StateObject private var beneficiaryViewModel = BeneficiaryViewModel()

    var body: some Scene {
        WindowGroup {
            NavigationView {
                if UserDefaults.standard.bool(forKey: "hasCompletedOnboarding") {
                    DashboardView()
                        .environmentObject(securityManager)
                        .environmentObject(vaultViewModel)
                        .environmentObject(beneficiaryViewModel)
                } else {
                    OnboardingView()
                        .environmentObject(securityManager)
                        .environmentObject(vaultViewModel)
                        .environmentObject(beneficiaryViewModel)
                }
            }
            .navigationViewStyle(StackNavigationViewStyle())
            .preferredColorScheme(.dark) // Theme is dark by default for a premium secure feel
        }
    }
}
