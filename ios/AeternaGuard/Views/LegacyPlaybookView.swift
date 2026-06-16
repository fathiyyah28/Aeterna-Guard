import SwiftUI

struct LegacyPlaybookView: View {
    @EnvironmentObject var vaultViewModel: VaultViewModel
    
    @State private var showingAddForm = false
    @State private var taskTitle = ""
    @State private var selectedCategory = "Legal"
    @State private var instructionsText = ""
    
    let categories = ["Legal", "Finance", "Account Closure", "Business", "Personal"]
    
    var body: some View {
        ZCornerBackground {
            VStack {
                if vaultViewModel.playbookItems.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "doc.plaintext.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.blue)
                        
                        Text("Playbook Instruksi Kosong")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        Text("Tuliskan instruksi langkah-demi-langkah bagi ahli waris untuk mengklaim aset hukum atau menutup akun pasca kejadian darurat.")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                        
                        Button(action: { showingAddForm = true }) {
                            Text("Buat Instruksi Pertama")
                                .font(.subheadline)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .padding()
                                .background(Color.blue)
                                .cornerRadius(10)
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List {
                        ForEach(vaultViewModel.playbookItems) { item in
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text(item.title)
                                        .font(.headline)
                                        .foregroundColor(.white)
                                    Spacer()
                                    Text(item.category)
                                        .font(.caption)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(Color.blue.opacity(0.2))
                                        .foregroundColor(.blue)
                                        .cornerRadius(6)
                                }
                                
                                Text(item.instructions)
                                    .font(.caption)
                                    .foregroundColor(.gray)
                                    .lineLimit(3)
                                    .padding(.top, 2)
                            }
                            .padding(.vertical, 4)
                            .listRowBackground(Color.white.opacity(0.04))
                        }
                        .onDelete(perform: deleteTask)
                    }
                    .listStyle(InsetGroupedListStyle())
                    
                    Button(action: { showingAddForm = true }) {
                        Text("Tambah Tugas Playbook")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Color.blue)
                            .cornerRadius(12)
                            .padding()
                    }
                }
            }
            .navigationTitle("Legacy Playbook")
        }
        .sheet(isPresented: $showingAddForm) {
            NavigationView {
                ZCornerBackground {
                    Form {
                        Section(header: Text("Tugas / Instruksi").foregroundColor(.gray)) {
                            TextField("Judul Tugas (e.g. Hubungi Notaris)", text: $taskTitle)
                                .foregroundColor(.white)
                                .listRowBackground(Color.white.opacity(0.04))
                            
                            Picker("Kategori", selection: $selectedCategory) {
                                ForEach(categories, id: \.self) { cat in
                                    Text(cat).tag(cat)
                                }
                            }
                            .foregroundColor(.white)
                            .listRowBackground(Color.white.opacity(0.04))
                        }
                        
                        Section(header: Text("Rincian Langkah").foregroundColor(.gray)) {
                            TextEditor(text: $instructionsText)
                                .frame(height: 120)
                                .foregroundColor(.white)
                                .listRowBackground(Color.white.opacity(0.04))
                                .overlay(
                                    Group {
                                        if instructionsText.isEmpty {
                                            Text("Tulis instruksi mendetail (nomor kontak, langkah hukum, lokasi dokumen fisik)...")
                                                .foregroundColor(.gray.opacity(0.5))
                                                .padding(.top, 8)
                                                .padding(.leading, 4)
                                        }
                                    },
                                    alignment: .topLeading
                                )
                        }
                    }
                    .navigationTitle("Tambah Instruksi")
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
                                saveTask()
                            }
                            .fontWeight(.bold)
                            .foregroundColor(.blue)
                            .disabled(taskTitle.isEmpty || instructionsText.isEmpty)
                        }
                    }
                }
            }
        }
    }
    
    private func saveTask() {
        vaultViewModel.addPlaybookItem(title: taskTitle, category: selectedCategory, instructions: instructionsText)
        resetForm()
        showingAddForm = false
    }
    
    private func deleteTask(at offsets: IndexSet) {
        vaultViewModel.deletePlaybookItem(at: offsets)
    }
    
    private func resetForm() {
        taskTitle = ""
        selectedCategory = "Legal"
        instructionsText = ""
    }
}
