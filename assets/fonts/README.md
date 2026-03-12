# 🔤 Panduan Download Font untuk Cyber Guardian

Font-font berikut digunakan untuk tema cyber/terminal. Download dan simpan di folder ini.

---

## Font yang Dibutuhkan

### 1. Share Tech Mono (WAJIB — untuk teks monospace/terminal)
**File yang dibutuhkan:** `ShareTechMono-Regular.ttf`

**Link download:**
- https://fonts.google.com/specimen/Share+Tech+Mono
- Klik **"Download family"** → Extract → copy `ShareTechMono-Regular.ttf` ke sini

---

### 2. Orbitron (WAJIB — untuk title & heading futuristik)
**File yang dibutuhkan:**
- `Orbitron-Regular.ttf`
- `Orbitron-Bold.ttf`

**Link download:**
- https://fonts.google.com/specimen/Orbitron
- Klik **"Download family"** → Extract → copy TTF files ke sini

---

### 3. (Opsional) Press Start 2P (untuk pixelart feel)
**File:** `PressStart2P-Regular.ttf`
- https://fonts.google.com/specimen/Press+Start+2P

---

## Cara Install ke Project

Setelah download, **semuanya sudah otomatis** — CyberTheme.gd akan menggunakan font ini:

```
assets/fonts/
├── ShareTechMono-Regular.ttf   ← WAJIB
├── Orbitron-Regular.ttf        ← WAJIB
└── Orbitron-Bold.ttf           ← Opsional
```

Jika font tidak ada, game otomatis fallback ke `Courier New / Consolas` yang tersedia di Windows.

---

## Alternatif Cepat — Copy dari Windows

Font Consolas sudah ada di Windows bawaan:

```powershell
# Di PowerShell, copy ke project:
Copy-Item "C:\Windows\Fonts\consola.ttf" "assets\fonts\ShareTechMono-Regular.ttf"
Copy-Item "C:\Windows\Fonts\consola.ttf" "assets\fonts\Orbitron-Regular.ttf"
```

> Ini bukan font yang ideal tapi cukup untuk testing sebelum font official diinstall.
