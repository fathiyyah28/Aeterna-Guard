import SwiftUI

struct BeneficiaryView: View {
    @EnvironmentObject var beneficiaryViewModel: BeneficiaryViewModel
    @Environment(\.presentationMode) var presentationMode
    
    @State private var showingAddForm = false
    @State private var fullName = ""
    @State private var email = ""
    @State private var phone = ""
    @State private var relationship = "Anak / Child"
    
    let relationships = ["Anak / Child", "Pasangan / Spouse", "Orang Tua / Parent", "Saudara / Sibling", "Rekan Bisnis / Partner", "Lainnya / Others"]
    
    var body: some View {
        ZCornerBackground {
            VStack {
                if beneficiaryViewModel.beneficiaries.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "person.badge.plus")
                            .font(.system(size: 60))
                            .foregroundColor(.purple)
                        
                        Text("Ahli Waris Belum Ditunjuk")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        Text("Tunjuk orang terpercaya (ahli waris) untuk menerima informasi enkripsi jika Dead Man Switch terpicu.")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                        
                        Button(action: { showingAddForm = true }) {
                            Text("Tambah Ahli Waris")
                                .font(.subheadline)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .padding()
                                .background(Color.purple)
                                .cornerRadius(10)
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List {
                        ForEach(beneficiaryViewModel.beneficiaries) { beneficiary in
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text(beneficiary.fullName)
                                        .font(.headline)
                                        .foregroundColor(.white)
                                    Spacer()
                                    Text(beneficiary.relationship)
                                        .font(.caption)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(Color.purple.opacity(0.2))
                                        .foregroundColor(.purple)
                                        .cornerRadius(6)
                                }
                                
                                HStack(spacing: 6) {
                                    Image(systemName: "envelope.fill")
                                    Text(beneficiary.email)
                                }
                                .font(.caption)
                                .foregroundColor(.gray)
                                
                                HStack(spacing: 6) {
                                    Image(systemName: "phone.fill")
                                    Text(beneficiary.phone)
                                }
                                .font(.caption)
                                .foregroundColor(.gray)
                            }
                            .padding(.vertical, 4)
                            .listRowBackground(Color.white.opacity(0.04))
                        }
                        .onDelete(perform: deleteBeneficiary)
                    }
                    .listStyle(InsetGroupedListStyle())
                    
                    Button(action: { showingAddForm = true }) {
                        Text("Tambah Ahli Waris Baru")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Color.purple)
                            .cornerRadius(12)
                            .padding()
                    }
                }
            }
            .navigationTitle("Manajemen Ahli Waris")
        }
        .sheet(isPresented: $showingAddForm) {
            NavigationView {
                ZCornerBackground {
                    Form {
                        Section(header: Text("Detail Kontak").foregroundColor(.gray)) {
                            TextField("Nama Lengkap", text: $fullName)
                                .foregroundColor(.white)
                                .listRowBackground(Color.white.opacity(0.04))
                            
                            TextField("Email", text: $email)
                                .keyboardType(.emailAddress)
                                .foregroundColor(.white)
                                .listRowBackground(Color.white.opacity(0.04))
                            
                            TextField("Nomor Telepon", text: $phone)
                                .keyboardType(.phonePad)
                                .foregroundColor(.white)
                                .listRowBackground(Color.white.opacity(0.04))
                        }
                        
                        Section(header: Text("Relasi").foregroundColor(.gray)) {
                            Picker("Hubungan", selection: $relationship) {
                                ForEach(relationships, id: \.self) { rel in
                                    Text(rel).tag(rel)
                                }
                            }
                            .foregroundColor(.white)
                            .listRowBackground(Color.white.opacity(0.04))
                        }
                    }
                    .navigationTitle("Tambah Ahli Waris")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .navigationBarLeading) {
                            Button("Batal") {
                                resetForm()
                                showingAddForm = false
                            }
                            .foregroundColor(.gray)
                        }
                        
                        ToolbarItem(placement: .navigationBarTrailing) {
                            Button("Simpan") {
                                saveBeneficiary()
                            }
                            .fontWeight(.bold)
                            .foregroundColor(.purple)
                            .disabled(fullName.isEmpty || email.isEmpty || phone.isEmpty)
                        }
                    }
                }
            }
        }
    }
    
    private func saveBeneficiary() {
        beneficiaryViewModel.addBeneficiary(name: fullName, email: email, phone: phone, relationship: relationship)
        resetForm()
        showingAddForm = false
    }
    
    private func deleteBeneficiary(at offsets: IndexSet) {
        beneficiaryViewModel.deleteBeneficiary(at: offsets)
    }
    
    private func resetForm() {
        fullName = ""
        email = ""
        phone = ""
        relationship = "Anak / Child"
    }
}
