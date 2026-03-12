# 🎮 GAME DESIGN DOCUMENT — Cyber Guardian

## Konsep Game
**Cyber Guardian** adalah game edukasi berbasis Android landscape mode dengan tema keamanan komputer.
Pemain berperan sebagai penjaga dunia digital yang melawan berbagai ancaman virus melalui sistem kuis interaktif.

---

## Mekanik Inti

### Battle System
1. Player berjalan otomatis ke kanan (auto-scroll)
2. Bertemu enemy → Battle scene muncul
3. Quiz muncul dengan **3 pilihan serangan**:
   - 🔥 **Firewall Blast** — Damage normal
   - 🔍 **Antivirus Scan** — Damage tinggi, bonus crit 25%
   - 🛡️ **Encryption Shield** — Damage rendah + heal player
4. Pilih jawaban yang **BENAR** → Serangan aktif → Enemy terkena damage
5. Pilih jawaban yang **SALAH** → Enemy menyerang → Player kehilangan HP
6. Enemy HP = 0 → Victory, lanjut
7. Player HP = 0 → Game Over

### Streak System
- Jawaban benar berturut-turut = **Streak Bonus**
- Streak x2: +50 score bonus
- Streak x3: +100 score bonus
- Streak reset saat jawaban salah

---

## Enemy Types & Behavior

| Virus | HP | Atk | Defense | Special |
|-------|-----|-----|---------|---------|
| Malware | 100 | 15 | 3 | Glitch effect |
| Spyware | 150 | 20 | 5 | Cloak (semi-transparan) |
| Trojan | 200 | 25 | 8 | Reveal true form saat battle |
| Worm | 250 | 30 | 10 | Self-replicate sekali di 50% HP |
| Ransomware | 300 | 35 | 15 | Rage Mode di 30% HP |

---

## Quiz Categories per Enemy

| Enemy | Kategori Soal | Jumlah Soal |
|-------|--------------|-------------|
| Malware | Programming Basics | 15 soal |
| Spyware | Cybersecurity | 15 soal |
| Trojan | Networking | 15 soal |
| Worm | OS Fundamentals | 15 soal |
| Ransomware | Cybersecurity Lanjut | 15 soal expert |

---

## Level Progression

| Level | Nama | Enemy Utama | Boss |
|-------|------|-------------|------|
| 1 | Network Gateway | Malware | - |
| 2 | Data Center | Spyware | - |
| 3 | Trojan Stronghold | Trojan | Trojan |
| 4 | Worm Tunnel | Worm | - |
| 5 | Cyber Wasteland | Mix | Spyware |
| 6 | Encrypted Zone | Mix | Trojan |
| 7 | Server Farm | Mix | Worm |
| 8 | Ransomware Outpost | Mix | Worm |
| 9 | Command Center | Mix Hard | Trojan |
| 10 | FINAL BATTLE | Mix Expert | Ransomware |

---

## UI Elements

### HUD (In-Game)
- Health Bar player (kiri atas)
- Score counter (tengah atas)
- Level indicator (kanan atas)
- Streak counter (bawah score)
- Pause button (kanan atas)

### Battle Screen
- Enemy dengan health bar
- Panel quiz (tengah-bawah)
- 3 tombol serangan dengan nama & deskripsi
- Panel hasil (benar/salah + penjelasan)
- Damage number floating

### Notifications
- Notifikasi green untuk success
- Notifikasi yellow untuk warning  
- Notifikasi red untuk danger
- Auto-hide setelah 3 detik

---

## Audio

| Situasi | Sound |
|---------|-------|
| Menu | Ambient cyberpunk musik |
| Adventure | Upbeat electronic |
| Battle | Intense battle music |
| Boss Fight | Epic boss music |
| Correct Answer | Success chime |
| Wrong Answer | Error buzz |
| Enemy Defeated | Victory SFX |
| Level Complete | Fanfare |
| Game Over | Somber tune |

---

## Monetization & Edukasi
Game ini adalah **EDUKASI MURNI** — tidak ada microtransaction.
Target pengguna: Pelajar SMK/SMA, mahasiswa IT, dan siapapun yang ingin belajar keamanan komputer.
