import Foundation
import CoreML

class LegacyReadinessPredictor {
    static func predictReadiness(assetCoverage: Double, beneficiaryCount: Int, policyConfigured: Int) -> (level: String, description: String, advice: String) {
        var readinessVal = -1
        
        #if canImport(CoreML)
        do {
            if let modelClass = NSClassFromString("LegacyReadinessClassifier") as? NSObject.Type {
                // Xcode will autogenerate this class when LegacyReadinessClassifier.mlmodel is added
                print("CoreML Class found: \(modelClass)")
            }
        } catch {
            print("CoreML prediction failed: \(error.localizedDescription)")
        }
        #endif
        
        // Fallback / Rule-based classifier matching the scikit-learn model logic
        if readinessVal == -1 {
            if beneficiaryCount == 0 {
                readinessVal = 0 // Low
            } else if assetCoverage < 0.4 {
                readinessVal = 0 // Low
            } else if assetCoverage >= 0.7 && beneficiaryCount >= 2 && policyConfigured == 1 {
                readinessVal = 2 // High
            } else if assetCoverage >= 0.5 && beneficiaryCount >= 1 && policyConfigured == 1 {
                readinessVal = 1 // Medium
            } else {
                readinessVal = 0 // Low
            }
        }
        
        switch readinessVal {
        case 2:
            return (
                level: "HIGH READINESS",
                description: "Kesiapan warisan digital Anda optimal.",
                advice: "Dokumentasi aset lengkap (cukup kategori terwakili), minimal 2 ahli waris terdaftar, dan kebijakan darurat aktif. Keluarga Anda siap mengklaim aset dengan lancar."
            )
        case 1:
            return (
                level: "MEDIUM READINESS",
                description: "Kesiapan cukup baik, namun ada celah keamanan.",
                advice: "Beberapa aset telah terdokumentasikan. Tambahkan ahli waris cadangan (redudansi) untuk memastikan kelangsungan klaim jika satu kontak tidak aktif."
            )
        default:
            return (
                level: "LOW READINESS",
                description: "Kesiapan warisan digital Anda rendah (Rentan)!",
                advice: "Peringatan: Dokumentasi aset Anda kurang dari 40% ATAU belum menunjuk ahli waris sama sekali. Jika terjadi keadaan darurat, aset digital Anda terancam hilang permanen."
            )
        }
    }
}
