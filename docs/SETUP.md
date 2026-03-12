# 🛡️ SETUP GUIDE — Cyber Guardian

## 📋 Daftar Instalasi Manual

Ikuti langkah-langkah ini secara **berurutan** sebelum membuka project di Godot.

---

## 1️⃣ Godot Engine 4.4+

> Ini adalah game engine utama. WAJIB diinstall.

1. Buka https://godotengine.org/download
2. Pilih **"Godot Engine 4.x (Standard)"** untuk Windows 64-bit
3. Download file `.zip`
4. Extract ke folder mudah diakses, misalnya: `C:\Tools\Godot\`
5. Buat shortcut ke `Godot_v4.x-stable_win64.exe`
6. **Tidak perlu installer** — langsung jalankan executable

**Verifikasi:**
```
Godot_v4.x_win64.exe --version
```

---

## 2️⃣ Blender 4.x

> Digunakan untuk modeling karakter dan monster.

1. Buka https://www.blender.org/download/
2. Download installer Windows (`.msi`)
3. Install dengan settings default
4. Verifikasi dengan membuka Blender → `Help > About Blender`

**Tips:**
- Aktifkan **Node Wrangler** add-on untuk shading yang lebih mudah
- Aktifkan **Rigify** add-on untuk rigging cepat

---

## 3️⃣ Android SDK & JDK 17 (untuk export ke Android)

### A. Install Android Studio
1. Buka https://developer.android.com/studio
2. Download dan install Android Studio
3. Saat setup wizard, install semua komponen yang direkomendasikan

### B. Install SDK Components
1. Buka Android Studio → **SDK Manager** (ikon di toolbar kanan atas)
2. Di tab **SDK Platforms**, centang:
   - Android 14.0 (API level 34) ✅
3. Di tab **SDK Tools**, centang:
   - Android SDK Build-Tools ✅
   - Android SDK Command-line Tools ✅
   - Android Emulator ✅
4. Klik **Apply** dan tunggu download selesai

### C. Install JDK 17
1. Buka https://adoptium.net/
2. Download **Temurin 17 LTS** untuk Windows x64
3. Install dengan settings default
4. **Tambahkan ke PATH** (installer biasanya otomatis)

### D. Konfigurasi di Godot
1. Buka Godot → **Editor > Editor Settings**
2. Cari **Export > Android**
3. Set path ke:
   - **Android SDK Path**: `C:\Users\[username]\AppData\Local\Android\Sdk`
   - **Java SDK Path**: `C:\Program Files\Eclipse Adoptium\jdk-17.x`

---

## 4️⃣ Git

1. Buka https://git-scm.com/download/win
2. Download installer dan jalankan
3. Pilih semua default, pastikan **"Git Bash"** dicentang
4. Verifikasi:
```bash
git --version
```

---

## 5️⃣ Python 3.x (Opsional — untuk script Blender standalone)

> Python sudah include di Blender, jadi ini hanya untuk testing script di luar Blender.

1. Buka https://www.python.org/downloads/
2. Download Python 3.11+
3. **PENTING**: Centang ✅ "Add Python to PATH" saat install
4. Verifikasi:
```bash
python --version
pip --version
```

---

## 🚀 Cara Membuka Project di Godot

1. Buka Godot Engine
2. Klik **"Import"** di Project Manager
3. Navigate ke: `C:\laragon\www\PKL\cyber_guardian\`
4. Pilih file `project.godot`
5. Klik **"Import & Edit"**
6. Tunggu Godot mengimpor semua resource

---

## 🎮 Cara Menjalankan Game (Test)

Di Godot Editor:
- Tekan `F5` untuk Run (dari main scene)
- Tekan `F6` untuk Run scene yang sedang dibuka

---

## 📱 Export ke Android

1. Di Godot: **Project > Export**
2. Klik **"Add..."** → pilih **Android**
3. Isi:
   - Unique Name: `com.cyberguardian.game`
   - Version: `1.0`
4. Pastikan Android SDK sudah terkonfigurasi
5. Klik **"Export Project"**

---

## 🔧 Troubleshooting

| Masalah | Solusi |
|---------|--------|
| Error "No Android export template" | Project > Install Android Build Template |
| Error JDK tidak ditemukan | Verifikasi path JDK di Editor Settings |
| Script GDScript error | Pastikan menggunakan Godot 4.x, bukan 3.x |
| Blender script error | Pastikan Blender 4.x dan Python 3.10+ |
