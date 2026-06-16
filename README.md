# Aeterna Guard: Digital Legacy & Asset Trust Agent (iOS & Web Prototype)

**Aeterna Guard** adalah aplikasi iOS *privacy-first* yang dirancang untuk membantu individu mengamankan, mendokumentasikan, dan mengatur keberadaan aset finansial serta digital mereka tanpa menyimpan kata sandi. Aplikasi ini menjamin bahwa ahli waris terpercaya (beneficiaries) dapat menemukan dan mengklaim hak mereka secara hukum jika terjadi keadaan darurat atau kematian pemilik melalui mekanisme otomatis **Dead Man's Switch**.

Sebagai platform kesiapan warisan digital, Aeterna Guard bertindak sebagai *registry* aman yang terenkripsi di sisi klien (*client-side encryption*) dan tidak memerlukan kata sandi/PIN utama untuk aset yang dicatat.

---

## 1. Spesifikasi Teknis (Tech Stack)

### **A. Mobile Application (iOS / SwiftUI)**
* **SwiftUI**: Framework deklaratif Apple untuk antarmuka pengguna yang dinamis dan berkinerja tinggi.
* **CryptoKit (Apple)**: Framework kriptografi native untuk enkripsi catatan aset menggunakan algoritma **AES-256-GCM**.
* **LocalAuthentication**: Framework untuk autentikasi biometrik (Face ID & Touch ID).
* **Keychain Services**: Penyimpanan kunci enkripsi secara aman di perangkat dengan perlindungan hardware **Secure Enclave**.
* **CoreData**: Database relasional lokal untuk menyimpan metadata profil, registry aset terenkripsi, ahli waris, dan instruksi playbook.

### **B. Machine Learning (CoreML / Python)**
* **Scikit-Learn / CoreMLTools**: Digunakan untuk melatih model klasifikasi kesiapan warisan (*Legacy Readiness Score*) di Python dan mengonversinya menjadi format `.mlmodel` untuk eksekusi offline di iOS.
* **CoreML Framework**: Framework iOS untuk menjalankan inferensi AI klasifikasi tingkat kesiapan secara lokal dan privat.

### **C. Interactive Web Simulator (HTML/CSS/JS)**
* **HTML5 & Vanilla CSS**: Desain UI premium bernuansa *Cyberpunk Glassmorphism* (skema warna Charcoal, Neon Blue, Emerald Green, dan Crimson Red).
* **JavaScript & LocalStorage**: Simulasi visual interaktif untuk alur enkripsi AES-256, simulasi Face ID, *emergency release workflow*, serta kalkulator kesiapan AI.

---

## 2. Struktur Folder Proyek

```
AETERNA GUARD/
├── README.md                       # Dokumentasi utama proyek
├── artifacts/                      # Berkas analisis & rancangan sistem
│   ├── implementation_plan.md      # Rencana implementasi detail
│   └── architecture_diagram.png    # Visualisasi arsitektur keamanan
├── ml/                             # Pipeline Machine Learning (Python)
│   ├── requirements.txt            # Library Python untuk melatih & konversi model
│   ├── generate_data.py            # Pembuat dataset kesiapan warisan digital
│   ├── train_risk_model.py         # Script pelatihan model klasifikasi kesiapan
│   └── convert_to_coreml.py        # Script konversi ke format Apple CoreML (.mlmodel)
├── ios/                            # Kode sumber aplikasi iOS (SwiftUI)
│   └── AeternaGuard/
│       ├── AeternaGuardApp.swift   # Entry point aplikasi SwiftUI
│       ├── Models/                 # Model Data CoreData & Swift struct
│       │   ├── UserProfile.swift   # Model metadata pemilik
│       │   ├── AssetRegistry.swift # Representasi lokasi aset terenkripsi
│       │   ├── Beneficiary.swift   # Informasi ahli waris dengan status verifikasi
│       │   ├── EmergencyPolicy.swift # Konfigurasi switch dan masa tenggang
│       │   ├── CheckInLog.swift    # Catatan check-in keaktifan
│       │   └── LegacyPlaybook.swift # Langkah instruksi administratif untuk ahli waris
│       ├── ViewModels/             # Logika bisnis & pengontrol data
│       │   ├── VaultViewModel.swift # Pengendali registry, playbook, dan kebijakan
│       │   ├── BeneficiaryViewModel.swift
│       │   ├── SecurityManager.swift # Manajemen Keychain, CryptoKit, & FaceID
│       │   └── LegacyReadinessPredictor.swift # Inferensi AI Kesiapan Warisan
│       └── Views/                  # Layar antarmuka SwiftUI
│           ├── OnboardingView.swift
│           ├── DashboardView.swift
│           ├── AddSecretView.swift
│           ├── BeneficiaryView.swift
│           ├── DeadManSwitchView.swift
│           ├── LegacyPlaybookView.swift # Layar pembuat instruksi tugas
│           └── SecurityCenterView.swift
└── web-prototype/                  # Simulator interaktif berbasis web (Windows preview)
    ├── index.html                  # Halaman dashboard simulasi
    ├── styles.css                  # Desain visual premium & responsive
    └── app.js                      # Logika enkripsi, alur rilis, & kalkulator AI
```

---

## 3. Alur Kerja Sistem (System Flow)

```mermaid
graph TD
    A[Pengguna Baru: Setup Profile] --> B[Autentikasi Biometrik & Pembuatan Kunci]
    B --> C[Input Data Asset Registry & Legacy Playbook]
    C --> D[Enkripsi AES-256 via CryptoKit]
    D --> E[Kunci Disimpan di Keychain / Data Terenkripsi di CoreData]
    E --> F[Pengguna Melakukan Check-In Berkala]
    F -->|Check-In Sukses| F
    F -->|Tidak Ada Respons / Melewati Batas Hari| G[Trigger Proses Verifikasi Inaktif]
    G --> H[Mulai Grace Period & Kirim Email/SMS Verifikasi ke Ahli Waris]
    H -->|Grace Period Berakhir Tanpa Respons Owner| I[Beneficiary Melakukan Verifikasi Identitas]
    I --> J[Dekripsi Data Vault Menggunakan Kunci yang Diotorisasi]
    J --> K[Asset Registry & Playbook Diserahkan ke Ahli Waris]
```

---

## 4. Arsitektur Keamanan (Security Architecture)

```
User Secret Notes (Plaintext)
       ↓
[ AES-256-GCM Encryption (CryptoKit) ] ← [ Encryption Key (Random 256-bit) ]
       ↓                                              ↓
Encrypted Notes (Base64 Ciphertext)           [ Secure Keychain Services ]
       ↓                                              ↓
[ CoreData SQLite Storage ]                  [ Protected by Secure Enclave / FaceID ]
```

* **Zero-Knowledge Registry**: Tidak ada kata sandi yang diketikkan di aplikasi. Hanya petunjuk penemuan aset dan instruksi legal yang disimpan. Semua catatan sensitif dienkripsi lokal dengan kunci dari hardware Secure Enclave.
* **Biometric Lock**: Kunci dekripsi Keychain diatur dengan kebijakan `.userPresence` yang mengharuskan otorisasi Face ID/Touch ID setiap kali diakses oleh pemilik saat hidup.

---

## 5. Model Ancaman & Solusi (Threat Model)

| Ancaman (Threat) | Deskripsi Ancaman | Solusi Aeterna Guard |
| :--- | :--- | :--- |
| **Device Theft** | Perangkat dicuri dan pelaku mencoba membuka aplikasi secara langsung. | Aplikasi dilindungi **Face ID / Touch ID**. Kunci Keychain tidak akan keluar tanpa verifikasi biometrik pemilik. |
| **Database Extraction** | Penyerang melakukan bypass OS dan mengekstrak database CoreData SQLite secara fisik. | Data di dalam database disimpan sebagai **Blob Terenkripsi AES-256**. Tanpa kunci enkripsi dari Keychain, data tidak dapat dibaca. |
| **Unauthorized Beneficiary** | Ahli waris mencoba mengklaim data lebih cepat saat pemilik masih aktif. | Mekanisme rilis data membutuhkan bukti inaktivitas (**Dead Man's Switch**) dan verifikasi **Grace Period** sebelum kunci didekripsi. |
| **False Inactivity Trigger** | Pengguna hanya lupa melakukan check-in namun masih sehat walafiat. | Sistem melakukan **Multi-Channel Verification** ke email/SMS pemilik sebelum beralih ke Grace Period dan Emergency Review Stage. |

---

## 6. Desain Database (Relational Schema)

### **1. Tabel `UserProfile`**
* `id`: `UUID` (Primary Key)
* `full_name`: `String`
* `email`: `String`
* `created_at`: `DateTime`

### **2. Tabel `AssetRegistry`**
* `id`: `UUID` (Primary Key)
* `asset_name`: `String`
* `category`: `String` (Banking, Investment, Crypto, Insurance, Business Assets, Intellectual Property, Digital Services)
* `encrypted_notes`: `Blob` (Petunjuk pemulihan terenkripsi AES-256)
* `created_at`: `DateTime`

### **3. Tabel `Beneficiary`**
* `id`: `UUID` (Primary Key)
* `full_name`: `String`
* `email`: `String`
* `phone`: `String`
* `relationship`: `String`
* `verification_status`: `String` (Unverified, Pending Verification, Verified)

### **4. Tabel `EmergencyPolicy`**
* `id`: `UUID` (Primary Key)
* `inactivity_days`: `Integer`
* `grace_period_days`: `Integer`
* `verification_method`: `String`

### **5. Tabel `CheckInLog`**
* `id`: `UUID` (Primary Key)
* `timestamp`: `DateTime`
* `status`: `String`

---

## 7. Cara Menjalankan Proyek

### **Langkah 1: Menjalankan Prototipe Web Simulator (Windows / Mac / Linux)**
Prototipe ini dirancang khusus untuk mempresentasikan fungsionalitas aplikasi dengan UI yang interaktif dan indah.
1. Masuk ke terminal dan jalankan server lokal di dalam direktori proyek:
   ```bash
   python -m http.server 8001
   ```
2. Buka browser Anda dan akses: **[http://localhost:8001/](http://localhost:8001/)**
3. Di dalam simulator, Anda dapat menguji:
   * **Dashboard & Security Center**: Status enkripsi, status biometrik, sisa hari check-in, dan **AI Legacy Readiness Score**.
   * **Simulasi Brankas**: Input data, visualisasi konversi plaintext ke ciphertext AES-256.
   * **Dead Man Switch & Alur Darurat**: Jalankan simulasi inaktivitas untuk melihat bagaimana status kepemilikan berubah dari *Active* → *Inactive* → *Grace Period* → *Beneficiary Verification* → *Data Released*.
   * **AI Readiness Calculator**: Gunakan modul AI untuk menghitung skor kesiapan warisan digital Anda secara langsung.

### **Langkah 2: Menyiapkan Pipeline AI (Python & CoreML)**
Untuk melatih dan mengekspor model klasifikasi kesiapan warisan (*Legacy Readiness Score*):
1. Masuk ke folder `ml/` dan instal dependensi:
   ```bash
   pip install -r requirements.txt
   ```
2. Buat data sintetis untuk simulasi data:
   ```bash
   python generate_data.py
   ```
3. Latih model klasifikasi (Random Forest Classifier):
   ```bash
   python train_risk_model.py
   ```
   *Ini akan menghasilkan file model terlatih `readiness_model.joblib`.*
4. Konversikan model ke format Apple CoreML:
   ```bash
   python convert_to_coreml.py
   ```
   *Menghasilkan file `LegacyReadinessClassifier.mlmodel` untuk diseret ke proyek Xcode.*

### **Langkah 3: Integrasi Kode iOS (Xcode / macOS)**
1. Buka Xcode dan buat proyek baru dengan jenis **App** berbasis **SwiftUI** bernama `AeternaGuard`.
2. Salin isi folder `ios/AeternaGuard/` (termasuk folder `Models`, `ViewModels`, dan `Views`) ke dalam proyek Xcode Anda.
3. Tambahkan file `LegacyReadinessClassifier.mlmodel` yang didapat dari Langkah 2 ke Xcode.
4. Jalankan aplikasi di iOS Simulator atau perangkat fisik Anda.
