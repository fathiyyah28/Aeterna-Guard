# Panduan Menjalankan Proyek Aeterna Guard

Dokumen ini berisi panduan langkah-demi-langkah untuk menyiapkan, menjalankan, dan menguji ketiga komponen utama dari sistem **Aeterna Guard**:
1. **Interactive Web Simulator** (Simulator Prototipe Web)
2. **Machine Learning Pipeline** (Pelatihan & Konversi Model AI)
3. **iOS Mobile Application** (Integrasi SwiftUI)

---

## 🖥️ 1. Menjalankan Interactive Web Simulator

Simulator web digunakan untuk mendemonstrasikan seluruh alur kerja sistem (seperti mekanisme *Dead Man's Switch*, visualisasi enkripsi AES-256 lokal, dan kalkulator kesiapan AI) secara interaktif langsung dari peramban (browser).

### Langkah-Langkah:
1. Buka terminal (PowerShell, Command Prompt, atau Terminal Git Bash).
2. Arahkan ke direktori proyek `web-prototype`:
   ```bash
   cd "d:/KULIAH/SEMESTER 6/magang/APA/AETERNA GUARD/web-prototype"
   ```
3. Jalankan server HTTP lokal bawaan Python (pastikan Python sudah terinstal di sistem Anda):
   ```bash
   python -m http.server 8001
   ```
4. Buka peramban internet Anda dan akses URL berikut:
   **[http://localhost:8001/](http://localhost:8001/)**

> [!TIP]
> Di dalam simulator web, klik tab **"Skenario DMS"** lalu klik **"Mulai Simulasi Inaktif"** untuk melihat visualisasi alur perpindahan status kepemilikan dari *Active* $\rightarrow$ *Inactive* $\rightarrow$ *Grace Period* $\rightarrow$ *Heir Verification* $\rightarrow$ *Data Disclosed* pada representasi layar iPhone.

---

## 🧠 2. Menyiapkan & Melatih Pipeline Machine Learning

Modul ini digunakan untuk melatih model klasifikasi tingkat kesiapan warisan digital (*Legacy Readiness Score*) menggunakan Scikit-Learn dan mengekspornya ke format Apple CoreML.

### Prasyarat:
* Python 3.8 atau versi di atasnya.
* Direkomendasikan menggunakan virtual environment untuk mengisolasi dependensi.

### Langkah-Langkah:
1. Buka terminal dan arahkan ke folder `ml`:
   ```bash
   cd "d:/KULIAH/SEMESTER 6/magang/APA/AETERNA GUARD/ml"
   ```
2. Instal pustaka Python yang diperlukan:
   ```bash
   pip install -r requirements.txt
   ```
3. Generate dataset sintetis untuk pelatihan model:
   ```bash
   python generate_data.py
   ```
   *Langkah ini akan menghasilkan file `legacy_readiness_dataset.csv`.*
4. Latih model klasifikasi (Random Forest Classifier):
   ```bash
   python train_risk_model.py
   ```
   *Langkah ini akan mengevaluasi akurasi model dan menghasilkan file biner model `readiness_model.joblib`.*
5. Konversikan model ke format Apple CoreML (opsional, disarankan dijalankan di macOS):
   ```bash
   python convert_to_coreml.py
   ```
   *Langkah ini akan menghasilkan file model `LegacyReadinessClassifier.mlmodel` yang siap dimasukkan ke dalam Xcode.*

> [!WARNING]
> Pustaka `coremltools` membutuhkan modul kompiler khusus yang biasanya terikat dengan platform macOS. Jika Anda menjalankan perintah konversi di Windows, Anda mungkin akan menemui kendala instalasi `coremltools`. Jika terjadi kendala, lakukan langkah konversi ini langsung di perangkat macOS atau unduh package pra-kompilasi.

---

## 📱 3. Integrasi & Menjalankan Aplikasi iOS (SwiftUI)

Aplikasi iOS dirancang menggunakan SwiftUI dengan fitur enkripsi tingkat tinggi berbasis hardware perangkat Apple.

### Prasyarat:
* Komputer dengan sistem operasi **macOS**.
* Perangkat lunak **Xcode** versi terbaru.
* Akun Developer Apple (opsional, untuk instalasi ke perangkat fisik).

### Langkah-Langkah Integrasi Proyek:
1. Buka **Xcode** di macOS Anda.
2. Buat proyek baru: Pilih **File** > **New** > **Project...**
   * Pilih template **App** di bawah tab **iOS**.
   * Beri nama proyek: `AeternaGuard`.
   * Pastikan Interface yang dipilih adalah **SwiftUI** dan Language yang dipilih adalah **Swift**.
3. Hapus file-file bawaan default (seperti `ContentView.swift` dan file App utama bawaan) agar tidak terjadi konflik penamaan class.
4. Salin seluruh isi folder dari repositori lokal Anda:
   * Pindahkan folder `Models`, `ViewModels`, dan `Views` beserta file `AeternaGuardApp.swift` ke dalam direktori proyek Xcode Anda.
   * Pastikan opsi *"Copy items if needed"* dicentang saat memasukkan folder ke Xcode.
5. Seret file model ML yang telah dibuat sebelumnya (`LegacyReadinessClassifier.mlmodel`) ke dalam daftar navigasi Xcode. Xcode akan otomatis membuat class wrapper Swift untuk model tersebut saat kompilasi.
6. Konfigurasi Biometrik (Face ID):
   * Buka berkas konfigurasi proyek `Info.plist` (atau di bawah tab *Info* pada target proyek Anda).
   * Tambahkan key: `Privacy - Face ID Usage Description`.
   * Isi deskripsinya, misalnya: *"Otorisasi Face ID diperlukan untuk mengamankan dan mendekripsi brankas data Anda."*
7. Pilih perangkat target simulator (misalnya *iPhone 15*) di pojok kiri atas Xcode, kemudian tekan tombol **Play** (atau tekan `Cmd + R`) untuk menjalankan aplikasi.

> [!NOTE]
> Aplikasi iOS menggunakan *rule-based fallback prediction* secara otomatis di file `LegacyReadinessPredictor.swift` jika model CoreML `.mlmodel` belum dimuat di dalam proyek Xcode. Ini mencegah aplikasi crash saat dijalankan untuk pertama kali dalam mode pengembangan.
