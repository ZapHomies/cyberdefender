# 🎨 BLENDER GUIDE — Cyber Guardian Asset Pipeline

## Overview Workflow

```
Modeling di Blender → Animasi → Export Script → Sprite Sheet PNG → Import ke Godot
```

---

## 📁 Struktur Folder Blender Scripts

```
blender/scripts/
├── setup_character.py    → Buat template karakter Guardian
├── setup_monster.py      → Buat template enemy/virus
├── export_sprite_sheet.py → Export animasi → sprite sheet PNG
└── export_to_godot.py    → Batch export semua asset sekaligus
```

---

## 🛡️ Step 1: Buat Karakter Guardian

1. Buka Blender → **File > New > General**
2. Hapus default cube (X → Delete)
3. Buka **Scripting** workspace (tab atas)
4. Klik **"New"** untuk buat teks baru
5. Copy-paste isi `setup_character.py`
6. Klik **▶️ Run Script**
7. Guardian template akan muncul di viewport

**Hasil:**
- Body karakter dasar (biru/cyan)
- Shield dan energy sword
- Armature dengan 16 bones
- 6 action slots: idle, run, attack, hurt, death, victory

---

## 👾 Step 2: Buat Monster/Virus

1. Buka scene baru di Blender
2. Buka `setup_monster.py` di Scripting
3. **Ubah baris ini** sesuai monster yang ingin dibuat:
   ```python
   MONSTER_TYPE = "malware"   # Ganti: spyware, trojan, worm, ransomware
   ```
4. Run Script

**Monster yang tersedia:**
| Type | Deskripsi Visual | Kompleksitas |
|------|-----------------|-------------|
| `malware` | Blob merah bergerigi | ⭐ |
| `spyware` | Ubur-ubur transparan bermata | ⭐⭐ |
| `trojan` | Template kuda besar | ⭐⭐⭐ |
| `worm` | Cacing panjang bersegmen | ⭐⭐ |
| `ransomware` | Boss besar bermahkota | ⭐⭐⭐⭐ |

---

## 🎬 Step 3: Animasi

Setelah template dibuat, tambahkan keyframe untuk setiap action:

### Frame Range untuk Setiap Animasi
| Animasi | Frame Start | Frame End | Keterangan |
|---------|------------|-----------|------------|
| idle | 1 | 8 | Loop idle (floating/breathing) |
| run | 9 | 16 | Bergerak ke kanan |
| attack | 17 | 24 | Serangan (satu pukulan) |
| hurt | 25 | 30 | Kena damage |
| death | 31 | 38 | Kematian |
| victory | 39 | 46 | Pose menang (player only) |

### Tips Animasi untuk Game
- **Idle**: Gerakan mengambang naik-turun ringan (5-10% skala)
- **Run**: Ayunan lengan dan kaki bergantian
- **Attack**: Cepat — 2-3 frame untuk impact
- **Hurt**: Flash ke putih di frame pertama, mundur sedikit
- **Death**: Terjatuh atau memudar dengan dissolve

---

## 🖼️ Step 4: Export Sprite Sheet

### Konfigurasi `export_sprite_sheet.py`:
```python
# Sesuaikan path output
OUTPUT_DIR = r"C:\laragon\www\PKL\cyber_guardian\assets\sprites"

# Resolusi sprite (sesuaikan dengan ukuran karakter)
FRAME_WIDTH  = 128  # Guardian: 128px, Ransomware: 200px
FRAME_HEIGHT = 128

# Nama karakter yang akan di-export
CHARACTER_NAME = "guardian"   # atau "malware", "spyware", dll
CATEGORY = "characters"       # atau "enemies"
```

### Jalankan Export:
1. Buka script `export_sprite_sheet.py`
2. Set `CHARACTER_NAME` dan `CATEGORY`
3. Run Script
4. File PNG akan tersimpan di `assets/sprites/[category]/[name]/`

---

## 🎮 Step 5: Import ke Godot

### Setup AnimatedSprite2D:
1. Di Godot Editor, pilih node `AnimatedSprite2D`
2. Di Inspector → `Sprite Frames` → klik **[New SpriteFrames]**
3. Di panel SpriteFrames yang muncul:
   - Klik **"Add Animation"** → nama: `idle`
   - Klik ikon folder di sebelah kanan
   - Navigate ke `assets/sprites/characters/guardian/`
   - Pilih `guardian_idle.png`
   - Set **Horizontal** = 8 (jumlah kolom)
   - Set **Vertical** = 1 (atau sesuai)
4. Ulangi untuk semua animasi (run, attack, hurt, death)

### Setup SpriteFrames Resource (.tres):
Alternatif yang lebih rapi — simpan sebagai resource:
```gdscript
# Di Inspector, klik SpriteFrames → Save As → guardian_frames.tres
# File .tres ini bisa di-reuse di scene lain
```

---

## 📐 Ukuran Sprite yang Direkomendasikan

| Asset | Lebar | Tinggi | Kolom |
|-------|-------|--------|-------|
| Guardian | 128px | 128px | 8 |
| Malware | 128px | 128px | 8 |
| Spyware | 140px | 140px | 8 |
| Trojan | 160px | 160px | 6 |
| Worm | 200px | 100px | 6 |
| Ransomware (Boss) | 200px | 200px | 6 |
| Background | 1920px | 1080px | 1 |

---

## 💡 Tips & Best Practices

1. **Selalu render dengan background transparan** (`film_transparent = True`)
2. **Gunakan Power-of-2 texture sizes** jika memungkinkan (128, 256, 512)
3. **Test animasi** di Blender sebelum export (Spacebar untuk play)
4. **Backup file .blend** sebelum menjalankan script export
5. **Naming convention**: `[character]_[animation].png` (contoh: `guardian_attack.png`)
