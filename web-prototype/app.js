// ==========================================================================
// STATE MANAGEMENT & DATA STORE
// ==========================================================================

let userProfile = {
    id: "u-98a21f87",
    fullName: "Aris Sitorus",
    email: "aris.sitorus@example.com",
    createdAt: "2026-06-16T12:00:00Z"
};

let assetRegistries = [
    {
        id: "v-87c2b6f1",
        assetName: "Bank BCA",
        category: "Banking",
        identifier: "80123849102",
        notes: "Rekening tabungan utama dan RDN saham. Hubungi RM BCA cabang Sudirman, Ibu Devi (+62 813-1111-2222) untuk rincian waris.",
        encryptedNotes: "U2FsdGVkX195yHG7c6hW/8PZtM1W/K9YlR0W6jL9yK0Z/H7yF7k=",
        createdAt: "2026-05-12T10:14:00Z"
    },
    {
        id: "v-3e9a12c8",
        assetName: "Stockbit Portfolio",
        category: "Investment",
        identifier: "aris.sitorus@mail.com",
        notes: "Portofolio investasi reksa dana dan saham. Akun terikat dengan RDN BCA. Kontak broker legal: support@stockbit.com.",
        encryptedNotes: "U2FsdGVkX19sYWY5N2M4OWQ1MzY1Mjg5YTdjYTc5YThjMA==",
        createdAt: "2026-06-01T14:32:00Z"
    },
    {
        id: "v-7d5e18a2",
        assetName: "Ledger Crypto Wallet",
        category: "Crypto",
        identifier: "0x71C...39f",
        notes: "Hardware wallet Ledger Nano S disimpan di brankas kecil kamar kerja. Lembar seed phrase backup tersimpan di Safe Deposit Box Mandiri.",
        encryptedNotes: "U2FsdGVkX19kYWY4OWMzOGM0NzY1Mjg5YThjM2Q0ZTRmNQ==",
        createdAt: "2026-06-10T09:00:00Z"
    }
];

let beneficiaries = [
    {
        id: "b-09d8e7f6",
        fullName: "Sarah Connor",
        email: "sarah@mail.com",
        phone: "+62 812-3456-7890",
        relationship: "Anak / Child",
        verificationStatus: "Verified"
    }
];

let playbookItems = [
    {
        id: "p-01",
        title: "Hubungi Notaris Warisan",
        category: "Legal",
        instructions: "Hubungi Siregar & Partners (+62 21-555-987). Beritahukan status inaktif pemilik untuk memproses wasiat hukum."
    },
    {
        id: "p-02",
        title: "Tutup Langganan SaaS",
        category: "Account Closure",
        instructions: "Hentikan auto-debet kartu kredit AWS, GitHub, Netflix, dan Spotify untuk meminimalkan financial leakage."
    }
];

let checkInLogs = [
    {
        id: "log-1",
        timestamp: new Date().toISOString(),
        status: "Registrasi Awal"
    }
];

let config = {
    inactivityDays: 90,
    gracePeriodDays: 7,
    verificationMethod: "Email OTP & SMS Verification",
    lastCheckIn: new Date(),
    daysRemaining: 90
};

// Simulation variables
let simInterval = null;
let currentSelectedSecretId = null;
let activeDbTable = 'profile';

// ==========================================================================
// APP INITIALIZATION & NAVIGATION
// ==========================================================================

document.addEventListener("DOMContentLoaded", () => {
    updateClock();
    setInterval(updateClock, 60000);
    
    // Initial renders
    renderVaultList();
    renderBeneficiaryList();
    renderPlaybookList();
    renderDbInspector();
    runAiCalculation();
    
    // Sync config
    document.getElementById("dms-days-remaining").innerText = config.daysRemaining;
});

function updateClock() {
    const now = new Date();
    let hours = now.getHours().toString().padStart(2, '0');
    let minutes = now.getMinutes().toString().padStart(2, '0');
    document.getElementById("ios-time-display").innerText = `${hours}:${minutes}`;
}

function navigateTo(screenId) {
    const screens = document.querySelectorAll(".app-screen");
    screens.forEach(s => s.classList.remove("active"));
    
    const target = document.getElementById(`screen-${screenId}`);
    if (target) {
        target.classList.add("active");
    }
    
    const navItems = document.querySelectorAll(".nav-item");
    navItems.forEach(n => n.classList.remove("active"));
    
    if (screenId === 'dashboard') {
        document.getElementById("nav-dash").classList.add("active");
    } else if (screenId === 'playbook') {
        document.getElementById("nav-playbook").classList.add("active");
    } else if (screenId === 'security-center') {
        document.getElementById("nav-sec").classList.add("active");
    }
}

function switchSandboxTab(tabId) {
    const tabs = document.querySelectorAll(".sandbox-tab");
    tabs.forEach(t => t.classList.remove("active"));
    
    const contents = document.querySelectorAll(".sandbox-content");
    contents.forEach(c => c.classList.remove("active"));
    
    event.currentTarget.classList.add("active");
    document.getElementById(tabId).classList.add("active");
}

// ==========================================================================
// REGISTRY & PLAYBOOK RENDERERS
// ==========================================================================

function renderVaultList() {
    const listContainer = document.getElementById("dashboard-vault-list");
    listContainer.innerHTML = "";
    
    assetRegistries.forEach(item => {
        const itemRow = document.createElement("div");
        itemRow.className = "vault-item-row";
        
        let icon = "fa-credit-card";
        if (item.category === "Crypto") icon = "fa-bitcoin-sign";
        else if (item.category === "Investment") icon = "fa-chart-line";
        else if (item.category === "Insurance") icon = "fa-heart-pulse";
        else if (item.category === "Business Assets") icon = "fa-briefcase";
        else if (item.category === "Intellectual Property") icon = "fa-file-signature";
        else if (item.category === "Digital Services") icon = "fa-globe";
        
        itemRow.innerHTML = `
            <div class="item-left">
                <div class="item-icon"><i class="fa-solid ${icon}"></i></div>
                <div class="item-info">
                    <h5>${item.assetName}</h5>
                    <span>${item.category} • ${item.identifier}</span>
                </div>
            </div>
            <div style="display:flex; gap: 6px;">
                <button class="item-btn" onclick="triggerFaceId('${item.id}')"><i class="fa-solid fa-eye"></i></button>
                <button class="item-btn btn-delete" onclick="deleteAsset('${item.id}')"><i class="fa-solid fa-trash-can"></i></button>
            </div>
        `;
        listContainer.appendChild(itemRow);
    });
}

function renderPlaybookList() {
    const listContainer = document.getElementById("app-playbook-list");
    listContainer.innerHTML = "";
    
    document.getElementById("count-playbook").innerText = `${playbookItems.length} Tugas`;
    
    if (playbookItems.length === 0) {
        listContainer.innerHTML = `
            <div style="text-align: center; padding: 30px; color: var(--color-gray);">
                <p>Belum ada instruksi.</p>
            </div>
        `;
        return;
    }
    
    playbookItems.forEach(item => {
        const row = document.createElement("div");
        row.className = "vault-item-row";
        row.innerHTML = `
            <div class="item-left">
                <div class="item-icon" style="background-color:rgba(59, 130, 246, 0.1); color: var(--color-blue);"><i class="fa-solid fa-clipboard-list"></i></div>
                <div class="item-info">
                    <h5>${item.title}</h5>
                    <span>${item.category}</span>
                </div>
            </div>
            <button class="item-btn btn-delete" onclick="deletePlaybookItem('${item.id}')"><i class="fa-solid fa-trash-can"></i></button>
        `;
        listContainer.appendChild(row);
    });
}

function openAddPlaybookForm() {
    document.getElementById("pb-title").value = "";
    document.getElementById("pb-instructions").value = "";
    navigateTo('add-playbook');
}

function saveNewPlaybookItem() {
    const title = document.getElementById("pb-title").value.trim();
    const category = document.getElementById("pb-category").value;
    const instructions = document.getElementById("pb-instructions").value.trim();
    
    if (!title || !instructions) {
        alert("Judul dan instruksi tidak boleh kosong!");
        return;
    }
    
    playbookItems.push({
        id: "p-" + Math.random().toString(36).substring(2, 10),
        title: title,
        category: category,
        instructions: instructions
    });
    
    renderPlaybookList();
    runAiCalculation();
    navigateTo('playbook');
}

function deletePlaybookItem(id) {
    if (confirm("Hapus item playbook ini?")) {
        playbookItems = playbookItems.filter(p => p.id !== id);
        renderPlaybookList();
        runAiCalculation();
    }
}

function openAddSecretModal() {
    document.getElementById("secret-name").value = "";
    document.getElementById("secret-identifier").value = "";
    document.getElementById("secret-content").value = "";
    navigateTo('add-secret');
    highlightGuideStep(2);
}

// Save Registry Item
function saveNewAsset() {
    const name = document.getElementById("secret-name").value.trim();
    const category = document.getElementById("secret-type").value;
    const identifier = document.getElementById("secret-identifier").value.trim();
    const content = document.getElementById("secret-content").value.trim();
    
    if (!name || !content || !identifier) {
        alert("Mohon isi semua field!");
        return;
    }
    
    const fakeCipher = "AES256[combined:" + btoa(content).substring(0, 16) + "...]";
    
    assetRegistries.push({
        id: "v-" + Math.random().toString(36).substring(2, 10),
        assetName: name,
        category: category,
        identifier: identifier,
        notes: content,
        encryptedNotes: fakeCipher,
        createdAt: new Date().toISOString()
    });
    
    renderVaultList();
    renderDbInspector();
    runAiCalculation();
    navigateTo('dashboard');
}

function deleteAsset(id) {
    if (confirm("Hapus aset terdaftar ini?")) {
        assetRegistries = assetRegistries.filter(item => item.id !== id);
        renderVaultList();
        renderDbInspector();
        runAiCalculation();
    }
}

// Biometric & Decryption Mocking
function triggerFaceId(itemId) {
    currentSelectedSecretId = itemId;
    const overlay = document.getElementById("faceid-overlay");
    overlay.style.display = "flex";
    
    setTimeout(() => {
        overlay.style.display = "none";
        revealSecret();
    }, 1800);
}

function revealSecret() {
    const item = assetRegistries.find(i => i.id === currentSelectedSecretId);
    if (item) {
        document.getElementById("modal-secret-name").innerText = item.assetName;
        document.getElementById("modal-secret-identifier").innerText = `IDENTITAS AKUN: ${item.identifier}`;
        document.getElementById("modal-secret-content").innerText = item.notes;
        document.getElementById("secret-view-modal").style.display = "flex";
    }
}

function closeSecretModal() {
    document.getElementById("secret-view-modal").style.display = "none";
    currentSelectedSecretId = null;
}

function copySecretToClipboard() {
    const text = document.getElementById("modal-secret-content").innerText;
    navigator.clipboard.writeText(text).then(() => {
        alert("Instruksi disalin!");
    });
}

// ==========================================================================
// BENEFICIARY OPERATIONS
// ==========================================================================

function renderBeneficiaryList() {
    const listContainer = document.getElementById("app-beneficiary-list");
    listContainer.innerHTML = "";
    
    document.getElementById("count-beneficiaries").innerText = beneficiaries.length;
    
    beneficiaries.forEach(ben => {
        const itemRow = document.createElement("div");
        itemRow.className = "vault-item-row";
        itemRow.innerHTML = `
            <div class="item-left">
                <div class="item-icon" style="background-color:rgba(139, 92, 246, 0.1); color: var(--color-purple);"><i class="fa-solid fa-user-shield"></i></div>
                <div class="item-info">
                    <h5>${ben.fullName}</h5>
                    <span>${ben.relationship} • <span class="text-green">${ben.verificationStatus}</span></span>
                </div>
            </div>
            <button class="item-btn btn-delete" onclick="deleteBeneficiary('${ben.id}')"><i class="fa-solid fa-user-minus"></i></button>
        `;
        listContainer.appendChild(itemRow);
    });
}

function openAddBeneficiaryForm() {
    document.getElementById("ben-name").value = "";
    document.getElementById("ben-email").value = "";
    document.getElementById("ben-phone").value = "";
    navigateTo('add-beneficiary');
}

function saveNewBeneficiary() {
    const name = document.getElementById("ben-name").value.trim();
    const email = document.getElementById("ben-email").value.trim();
    const phone = document.getElementById("ben-phone").value.trim();
    const relation = document.getElementById("ben-relation").value;
    
    if (!name || !email || !phone) {
        alert("Mohon lengkapi data kontak ahli waris!");
        return;
    }
    
    beneficiaries.push({
        id: "b-" + Math.random().toString(36).substring(2, 10),
        fullName: name,
        email: email,
        phone: phone,
        relationship: relation,
        verificationStatus: "Verified"
    });
    
    renderBeneficiaryList();
    renderDbInspector();
    runAiCalculation();
    navigateTo('beneficiaries');
}

function deleteBeneficiary(id) {
    if (confirm("Hapus ahli waris ini?")) {
        beneficiaries = beneficiaries.filter(b => b.id !== id);
        renderBeneficiaryList();
        renderDbInspector();
        runAiCalculation();
    }
}

// ==========================================================================
// CHECK-IN & DMS SETTINGS
// ==========================================================================

function performManualCheckIn() {
    config.lastCheckIn = new Date();
    config.daysRemaining = config.inactivityDays;
    
    document.getElementById("dms-days-remaining").innerText = config.daysRemaining;
    document.getElementById("txt-last-checkin").innerText = "Baru Saja";
    
    updateProgressRing();
    alert("Check-in berhasil! Timer keaktifan disetel ulang.");
    highlightGuideStep(2); // Advance to Step 2
}

function updateProgressRing() {
    const percent = Math.round((config.daysRemaining / config.inactivityDays) * 100);
    document.getElementById("dms-percent").innerText = `${percent}%`;
    
    const circle = document.getElementById("dms-circle-bar");
    circle.setAttribute("stroke-dasharray", `${percent}, 100`);
    
    if (percent > 50) circle.style.stroke = "var(--color-green)";
    else if (percent > 15) circle.style.stroke = "var(--color-orange)";
    else circle.style.stroke = "var(--color-red)";
}

function updateReleaseSettings() {
    const inactivity = parseInt(document.getElementById("settings-inactivity").value);
    const grace = parseInt(document.getElementById("settings-grace").value);
    const method = document.getElementById("settings-method").value;
    
    config.inactivityDays = inactivity;
    config.daysRemaining = inactivity;
    config.gracePeriodDays = grace;
    config.verificationMethod = method;
    
    document.getElementById("dms-days-remaining").innerText = inactivity;
    updateProgressRing();
    
    // Sync sandbox setting
    document.getElementById("ai-policy").value = "1";
    
    runAiCalculation();
}

function proceedToDashboardFromOnboarding() {
    navigateTo('dashboard');
}

// ==========================================================================
// SQLITE INSPECTOR
// ==========================================================================

function switchDbTable(tableName) {
    activeDbTable = tableName;
    
    document.getElementById("btn-tbl-profile").classList.remove("active");
    document.getElementById("btn-tbl-registry").classList.remove("active");
    document.getElementById("btn-tbl-beneficiary").classList.remove("active");
    
    document.getElementById(`btn-tbl-${tableName}`).classList.add("active");
    renderDbInspector();
}

function renderDbInspector() {
    const codeView = document.getElementById("db-code-view");
    
    if (activeDbTable === 'profile') {
        let sql = `-- Table: UserProfile\n`;
        sql += `INSERT INTO UserProfile (id, full_name, email, created_at)\n`;
        sql += `VALUES ('${userProfile.id}', '${userProfile.fullName}', '${userProfile.email}', '${userProfile.createdAt}');\n`;
        codeView.innerText = sql;
    } else if (activeDbTable === 'registry') {
        let sql = `-- Table: AssetRegistry\n`;
        assetRegistries.forEach(a => {
            sql += `INSERT INTO AssetRegistry (id, asset_name, category, encrypted_notes, created_at)\n`;
            sql += `VALUES ('${a.id}', '${a.assetName}', '${a.category}', '${a.encryptedNotes}', '${a.createdAt}');\n\n`;
        });
        codeView.innerText = sql;
    } else {
        let sql = `-- Table: Beneficiary\n`;
        beneficiaries.forEach(b => {
            sql += `INSERT INTO Beneficiary (id, full_name, email, phone, relationship, verification_status)\n`;
            sql += `VALUES ('${b.id}', '${b.fullName}', '${b.email}', '${b.phone}', '${b.relationship}', '${b.verificationStatus}');\n\n`;
        });
        codeView.innerText = sql;
    }
}

// ==========================================================================
// AI LEGACY READINESS SCORE (COREML)
// ==========================================================================

function runAiCalculation() {
    // Collect from sandbox values
    const coverage = parseInt(document.getElementById("ai-coverage").value);
    const benCount = parseInt(document.getElementById("ai-beneficiary").value);
    const policyConfigured = parseInt(document.getElementById("ai-policy").value);
    
    // Update labels
    document.getElementById("val-ai-coverage").innerText = `${coverage}%`;
    document.getElementById("val-ai-beneficiary").innerText = benCount;
    document.getElementById("val-ai-policy").innerText = policyConfigured === 1 ? "Ya" : "Tidak";
    
    let level = "LOW READINESS";
    let desc = "Kesiapan warisan digital Anda rendah (Rentan)!";
    let advice = "Peringatan: Dokumentasi kategori aset minim atau Anda belum menunjuk ahli waris sama sekali.";
    
    // Rule Logic matching train_risk_model.py
    if (benCount === 0) {
        level = "LOW READINESS";
        desc = "Kesiapan rendah (Rentan) - Ahli Waris Kosong.";
        advice = "Anda belum menunjuk ahli waris sama sekali. Jika terjadi keadaan darurat, seluruh catatan aset Anda tidak akan pernah bisa diakses siapapun.";
    } else if (coverage < 40) {
        level = "LOW READINESS";
        desc = "Cakupan aset terlalu rendah.";
        advice = "Dokumentasikan minimal 3 kategori aset (Banking, Investasi, Asuransi, dll.) agar keluarga memiliki kepastian letak kekayaan digital Anda.";
    } else if (coverage >= 70 && benCount >= 2 && policyConfigured === 1) {
        level = "HIGH READINESS";
        desc = "Kesiapan warisan digital Anda optimal.";
        advice = "Dokumentasi kategori lengkap, ada redundansi ahli waris (minimal 2 kontak), dan konfigurasi switch telah disesuaikan.";
    } else if (coverage >= 50 && benCount >= 1 && policyConfigured === 1) {
        level = "MEDIUM READINESS";
        desc = "Kesiapan cukup baik, namun ada celah keamanan.";
        advice = "Aset terdokumentasikan dengan baik. Tambahkan ahli waris cadangan (redudansi) untuk memastikan kelancaran jika satu ahli waris tidak aktif.";
    }
    
    // Update sandbox card
    const card = document.getElementById("ai-result-box");
    card.className = "ai-result-card";
    
    if (level === "MEDIUM READINESS") card.classList.add("risk-med");
    else if (level === "HIGH READINESS") card.classList.add("risk-green"); // custom high color
    
    document.getElementById("ai-risk-badge").innerText = level;
    document.getElementById("ai-risk-desc").innerText = desc;
    document.getElementById("ai-risk-advice").innerText = advice;
    
    // Sync to iPhone view
    const appRiskBadge = document.getElementById("app-risk-badge");
    if (appRiskBadge) {
        appRiskBadge.innerText = level;
        if (level === "HIGH READINESS") appRiskBadge.style.backgroundColor = "var(--color-green)";
        else if (level === "MEDIUM READINESS") appRiskBadge.style.backgroundColor = "var(--color-orange)";
        else appRiskBadge.style.backgroundColor = "var(--color-red)";
        
        document.getElementById("app-risk-desc").innerText = `${desc} ${advice}`;
    }
}

// ==========================================================================
// EMERGENCY WORKFLOW SIMULATION
// ==========================================================================

function simulateInactivity() {
    highlightGuideStep(3); // Advance to Step 3
    document.getElementById("btn-sim-inactivity").disabled = true;
    document.getElementById("btn-reset-sim").disabled = false;
    
    let days = config.inactivityDays;
    
    const step1 = document.getElementById("t-step-1");
    const step2 = document.getElementById("t-step-2");
    const step3 = document.getElementById("t-step-3");
    const step4 = document.getElementById("t-step-4");
    const step5 = document.getElementById("t-step-5");
    
    step1.className = "timeline-step active";
    step2.className = "timeline-step";
    step3.className = "timeline-step";
    step4.className = "timeline-step";
    step5.className = "timeline-step";
    
    document.querySelector(".glow-circle.red").style.opacity = "0.2";
    
    // Step 1: Active Owner countdown
    simInterval = setInterval(() => {
        days -= Math.ceil(config.inactivityDays / 10);
        if (days <= 0) {
            days = 0;
            clearInterval(simInterval);
            
            // Step 2: Multi-Step Verification
            step1.className = "timeline-step completed";
            step2.className = "timeline-step active inactive-warn";
            
            config.daysRemaining = 0;
            document.getElementById("dms-days-remaining").innerText = 0;
            updateProgressRing();
            
            setTimeout(() => {
                runGracePeriodSimulation(step2, step3, step4, step5);
            }, 1800);
        } else {
            config.daysRemaining = days;
            document.getElementById("dms-days-remaining").innerText = days;
            updateProgressRing();
        }
    }, 150);
}

function runGracePeriodSimulation(step2, step3, step4, step5) {
    step2.className = "timeline-step completed";
    step3.className = "timeline-step active grace-countdown";
    
    showIphoneEmergencyNotice();
    
    let grace = config.gracePeriodDays;
    const graceInt = setInterval(() => {
        grace -= 1;
        if (grace <= 0) {
            clearInterval(graceInt);
            
            // Step 4: Heir Verification
            step3.className = "timeline-step completed";
            step4.className = "timeline-step active";
            
            showHeirVerificationScreen();
            highlightGuideStep(4); // Advance to Step 4
        }
    }, 400);
}

function showIphoneEmergencyNotice() {
    navigateTo('dashboard');
    
    // Prepend emergency notice inside simulator dashboard
    const notice = document.createElement("div");
    notice.id = "app-emergency-banner";
    notice.style.cssText = `
        background-color: rgba(239, 68, 68, 0.15);
        border: 1px solid var(--color-red);
        border-radius: 12px;
        padding: 10px;
        margin-bottom: 12px;
        font-size: 10px;
        line-height: 1.4;
        color: #fff;
    `;
    notice.innerHTML = `
        <h5 style="color:var(--color-red); font-weight:700; margin-bottom: 2px;"><i class="fa-solid fa-triangle-exclamation"></i> VERIFIKASI KEAKTIFAN</h5>
        Pemilik terdeteksi inaktif. Ping multi-saluran dikirim ke perangkat Anda. Menunggu tanggapan (Grace Period).
    `;
    
    const dashboard = document.getElementById("screen-dashboard");
    dashboard.insertBefore(notice, dashboard.children[1]);
}

function showHeirVerificationScreen() {
    const screen = document.getElementById("screen-dashboard");
    screen.innerHTML = `
        <div style="padding-top: 40px; text-align: center; display:flex; flex-direction:column; gap:16px; height:100%; justify-content:center;">
            <div style="font-size: 40px; color: var(--color-red);"><i class="fa-solid fa-file-signature"></i></div>
            <h4 style="font-family: var(--font-outfit); font-weight:700;">Verifikasi Ahli Waris</h4>
            <p style="font-size: 10.5px; color: var(--color-gray); line-height:1.5;">OTP rilis aset dikirim ke email ahli waris <strong>Sarah Connor (sarah@mail.com)</strong>. Silakan masukkan kode untuk memverifikasi.</p>
            
            <div style="display:flex; justify-content:center; gap:8px;">
                <input type="text" value="A" disabled style="width:34px; height:34px; text-align:center; background:#1e1e2d; border:1px solid var(--border-color); border-radius:6px; color:#fff; font-weight:700;">
                <input type="text" value="E" disabled style="width:34px; height:34px; text-align:center; background:#1e1e2d; border:1px solid var(--border-color); border-radius:6px; color:#fff; font-weight:700;">
                <input type="text" value="T" disabled style="width:34px; height:34px; text-align:center; background:#1e1e2d; border:1px solid var(--border-color); border-radius:6px; color:#fff; font-weight:700;">
                <input type="text" value="7" disabled style="width:34px; height:34px; text-align:center; background:#1e1e2d; border:1px solid var(--border-color); border-radius:6px; color:#fff; font-weight:700;">
            </div>

            <button class="btn btn-primary" onclick="releaseDataToHeirs()" style="margin-top:10px;">Klaim & Dekripsi Registry</button>
        </div>
    `;
}

function releaseDataToHeirs() {
    highlightGuideStep(5); // Advance to Step 5
    const step4 = document.getElementById("t-step-4");
    const step5 = document.getElementById("t-step-5");
    
    step4.className = "timeline-step completed";
    step5.className = "timeline-step active completed";
    
    const screen = document.getElementById("screen-dashboard");
    
    let html = "";
    assetRegistries.forEach(item => {
        html += `
            <div style="background-color:rgba(16,185,129,0.04); border:1px solid rgba(16,185,129,0.2); border-radius:10px; padding:10px; margin-bottom:8px;">
                <div style="display:flex; justify-content:space-between; margin-bottom:4px;">
                    <strong style="font-size:11px; color:#fff;">${item.assetName} (${item.category})</strong>
                    <span style="font-size:8px; background:rgba(16,185,129,0.15); color:var(--color-green); padding:2px 4px; border-radius:4px; font-weight:bold;">DISCLOSED</span>
                </div>
                <div style="font-size:10px; color:var(--color-gray); margin-bottom:4px;"><strong>ID Akun:</strong> ${item.identifier}</div>
                <div style="font-size:10.5px; color:var(--color-green); line-height:1.4;">${item.notes}</div>
            </div>
        `;
    });
    
    let playbookHtml = "";
    playbookItems.forEach(pb => {
        playbookHtml += `
            <div style="background-color:rgba(59,130,246,0.04); border:1px solid rgba(59,130,246,0.2); border-radius:10px; padding:10px; margin-bottom:8px;">
                <div style="font-weight:bold; font-size:11px; color:#fff; margin-bottom:4px;">Tugas: ${pb.title} (${pb.category})</div>
                <div style="font-size:10px; color:var(--color-gray); line-height:1.4;">${pb.instructions}</div>
            </div>
        `;
    });
    
    screen.innerHTML = `
        <div style="padding-top:10px; display:flex; flex-direction:column; gap:10px; height:100%;">
            <div style="display:flex; align-items:center; gap:8px;">
                <i class="fa-solid fa-circle-check text-green" style="font-size:16px;"></i>
                <h4 style="font-family: var(--font-outfit); font-weight:700; margin:0;">Registry Terdekripsi</h4>
            </div>
            
            <div style="flex:1; overflow-y:auto; padding-right:2px;">
                <div style="font-size:9.5px; font-weight:bold; color:var(--color-green); margin-bottom:6px; text-transform:uppercase;">1. Daftar Catatan Aset Terenkripsi</div>
                ${html}
                
                <div style="font-size:9.5px; font-weight:bold; color:var(--color-blue); margin-top:12px; margin-bottom:6px; text-transform:uppercase;">2. Legacy Playbook Instruksi</div>
                ${playbookHtml}
            </div>

            <button class="btn btn-secondary btn-xs" onclick="resetSimulator()" style="margin-top:4px;"><i class="fa-solid fa-rotate-left"></i> Reset Demo</button>
        </div>
    `;
}

function resetSimulator() {
    clearInterval(simInterval);
    highlightGuideStep(1); // Reset to Step 1
    config.daysRemaining = config.inactivityDays;
    document.getElementById("dms-days-remaining").innerText = config.daysRemaining;
    updateProgressRing();
    
    const screen = document.getElementById("screen-dashboard");
    screen.innerHTML = `
        <!-- Dashboard Header -->
        <div class="app-header">
            <div class="header-left">
                <span class="app-subtitle">AETERNA GUARD</span>
                <h3 class="app-title">Dashboard Legacy</h3>
            </div>
            <button class="icon-btn" onclick="navigateTo('security-center')">
                <i class="fa-solid fa-shield-heart text-green"></i>
            </button>
        </div>

        <!-- DMS Status Card -->
        <div class="dms-card">
            <div class="dms-left">
                <span class="dms-card-label">Dead Man's Switch Agent</span>
                <div class="dms-timer">
                    <span id="dms-days-remaining">${config.daysRemaining}</span>
                    <span class="dms-days-label">Hari Tersisa</span>
                </div>
            </div>
            <div class="dms-right">
                <div class="dms-circle-progress">
                    <svg viewBox="0 0 36 36" class="circular-chart">
                        <path class="circle-bg" d="M18 2.0845 a 15.9155 15.9155 0 0 1 0 31.831 a 15.9155 15.9155 0 0 1 0 -31.831" />
                        <path class="circle" id="dms-circle-bar" stroke-dasharray="100, 100" d="M18 2.0845 a 15.9155 15.9155 0 0 1 0 31.831 a 15.9155 15.9155 0 0 1 0 -31.831" />
                    </svg>
                    <div class="circle-text" id="dms-percent">100%</div>
                </div>
            </div>
            <div class="dms-footer">
                <span class="last-checkin-txt">Aktif check-in: <span id="txt-last-checkin">Baru Saja</span></span>
                <button class="btn btn-xs btn-green" onclick="performManualCheckIn()">
                    <i class="fa-solid fa-fingerprint"></i> Check-in
                </button>
            </div>
        </div>

        <!-- Quick Menu -->
        <div class="app-menu-row">
            <div class="app-menu-card" onclick="navigateTo('beneficiaries')">
                <i class="fa-solid fa-users text-purple"></i>
                <div class="card-val" id="count-beneficiaries">${beneficiaries.length}</div>
                <div class="card-lbl">Ahli Waris</div>
            </div>
            <div class="app-menu-card" onclick="navigateTo('playbook')">
                <i class="fa-solid fa-book-bookmark text-blue"></i>
                <div class="card-val" id="count-playbook">${playbookItems.length} Tugas</div>
                <div class="card-lbl">Playbook</div>
            </div>
        </div>

        <!-- Registry Section -->
        <div class="vault-section">
            <div class="section-title-row">
                <h4>Registry Aset Digital</h4>
                <button class="add-btn" onclick="openAddSecretModal()">
                    <i class="fa-solid fa-plus-circle"></i> Tambah
                </button>
            </div>

            <div class="vault-items-list" id="dashboard-vault-list">
                <!-- Rendered dynamically by JS -->
            </div>
        </div>
    `;
    
    // Reset Timeline Steps
    const step1 = document.getElementById("t-step-1");
    const step2 = document.getElementById("t-step-2");
    const step3 = document.getElementById("t-step-3");
    const step4 = document.getElementById("t-step-4");
    const step5 = document.getElementById("t-step-5");
    
    step1.className = "timeline-step active";
    step2.className = "timeline-step";
    step3.className = "timeline-step";
    step4.className = "timeline-step";
    step5.className = "timeline-step";
    
    document.querySelector(".glow-circle.red").style.opacity = "0";
    
    renderVaultList();
    updateProgressRing();
    runAiCalculation();
    
    document.getElementById("btn-sim-inactivity").disabled = false;
    document.getElementById("btn-reset-sim").disabled = true;
}

// ==========================================================================
// INTERACTIVE GUIDED TOUR CONTROLLER
// ==========================================================================

function highlightGuideStep(stepNumber) {
    // Remove active class from all guide cards
    for (let i = 1; i <= 5; i++) {
        const card = document.getElementById(`guide-step-card-${i}`);
        if (card) {
            card.classList.remove("active");
        }
    }
    
    // Add active class to selected card
    const targetCard = document.getElementById(`guide-step-card-${stepNumber}`);
    if (targetCard) {
        targetCard.classList.add("active");
    }
    
    // Perform helper navigations to make the interface match the step!
    if (stepNumber === 1) {
        navigateTo('dashboard');
        switchSandboxTab('sw-trigger');
    } else if (stepNumber === 2) {
        navigateTo('dashboard');
    } else if (stepNumber === 3) {
        switchSandboxTab('sw-trigger');
    } else if (stepNumber === 4) {
        switchSandboxTab('sw-trigger');
    }
}
