import SwiftUI

struct AddSecretView: View {
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var vaultViewModel: VaultViewModel
    @EnvironmentObject var securityManager: SecurityManager
    
    @State private var assetName = ""
    @State private var selectedCategory: AssetCategory = .banking
    @State private var accountIdentifier = ""
    @State private var recoveryInstructions = ""
    
    @State private var showingAlert = false
    @State private var alertTitle = ""
    @State private var alertMessage = ""
    @State private var isSuccess = false
    
    var body: some View {
        NavigationView {
            ZCornerBackground {
                Form {
                    Section(header: Text("Informasi Aset").foregroundColor(.gray)) {
                        TextField("Nama Layanan (e.g. Bank BCA, Indodax)", text: $assetName)
                            .foregroundColor(.white)
                            .listRowBackground(Color.white.opacity(0.04))
                        
                        Picker("Kategori Aset", selection: $selectedCategory) {
                            ForEach(AssetCategory.allCases, id: \.self) { cat in
                                HStack {
                                    Image(systemName: cat.icon)
                                    Text(cat.rawValue)
                                }
                                .tag(cat)
                            }
                        }
                        .foregroundColor(.white)
                        .listRowBackground(Color.white.opacity(0.04))
                        
                        TextField("Identitas Akun (e.g. No Rekening, Email Login)", text: $accountIdentifier)
                            .foregroundColor(.white)
                            .listRowBackground(Color.white.opacity(0.04))
                    }
                    
                    Section(header: Text("Instruksi Pemulihan (Terenkripsi)").foregroundColor(.gray), footer: Text("PERINGATAN: Jangan masukkan kata sandi utama/PIN. Cukup tuliskan letak kunci fisik, kontak manager, atau petunjuk pemulihan bagi ahli waris.").foregroundColor(.gray)) {
                        TextEditor(text: $recoveryInstructions)
                            .frame(height: 120)
                            .foregroundColor(.white)
                            .listRowBackground(Color.white.opacity(0.04))
                            .overlay(
                                Group {
                                    if recoveryInstructions.isEmpty {
                                        Text("Tulis rincian: 'Dokumen polis ada di lemari berkas nomor 2', 'Hubungi Relationship Manager Budi di BCA cabang FX', dll.")
                                            .foregroundColor(.gray.opacity(0.5))
                                            .padding(.top, 8)
                                            .padding(.leading, 4)
                                    }
                                },
                                alignment: .topLeading
                            )
                    }
                }
                .navigationTitle("Dokumentasikan Aset")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button("Batal") {
                            presentationMode.wrappedValue.dismiss()
                        }
                        .foregroundColor(.gray)
                    }
                    
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Simpan") {
                            saveAsset()
                        }
                        .fontWeight(.bold)
                        .foregroundColor(.blue)
                        .disabled(assetName.isEmpty || recoveryInstructions.isEmpty)
                    }
                }
            }
        }
        .alert(isPresented: $showingAlert) {
            Alert(
                title: Text(alertTitle),
                message: Text(alertMessage),
                dismissButton: .default(Text("OK")) {
                    if isSuccess {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            )
        }
    }
    
    private func saveAsset() {
        let fullNotes = "ID Akun: \(accountIdentifier)\nInstruksi Pemulihan: \(recoveryInstructions)"
        let success = vaultViewModel.addAsset(
            name: assetName,
            category: selectedCategory,
            plaintextNotes: fullNotes,
            securityManager: securityManager
        )
        
        if success {
            isSuccess = true
            alertTitle = "Aset Didokumentasikan"
            alertMessage = "Lokasi dan panduan akses aset digital Anda berhasil dienkripsi dan disimpan."
            showingAlert = true
        } else {
            isSuccess = false
            alertTitle = "Gagal Menyimpan"
            alertMessage = "Gagal melakukan enkripsi lokal. Periksa Keychain Anda."
            showingAlert = true
        }
    }
}
