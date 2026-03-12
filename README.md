# Cyber Guardian

Game edukasi side-scrolling berbasis kuis tentang keamanan siber. Dibuat dengan Godot 4.6.

## Gameplay

Karakter Guardian melawan virus (Malware, Spyware, Trojan, Worm, Ransomware) melalui sistem kuis tanya-jawab. Jawaban yang benar menghasilkan serangan ke musuh, jawaban salah menguras HP pemain.

## Cara Main

1. Buka project di Godot Engine 4.6
2. Jalankan `tools/asset_generator.gd` (Script → Run) untuk generate placeholder sprite
3. Jalankan `tools/sprite_setup.gd` untuk buat SpriteFrames resource
4. Jalankan `tools/game_world_setup.gd` untuk assign sprite ke scene
5. Tekan F5 untuk main

## Struktur Folder

```
src/
  battle/       - BattleManager, BattleUI
  core/         - GameManager, AudioManager, EventBus, SceneManager
  entities/     - Player, Enemy scripts
  levels/       - BaseLevel controller
  quiz/         - QuizManager, QuestionBank, Question
  ui/           - HUD, MainMenu, GameOver

assets/
  sprites/      - Character dan background sprites
  fonts/        - Orbitron (title), ShareTechMono (body)
  audio/        - BGM dan SFX
  shaders/      - Scanline, Neon border, Glitch effects

scenes/         - Semua .tscn scene files
tools/          - Editor scripts untuk setup
```

## Tech Stack

- **Engine:** Godot 4.6 (GDScript)
- **Renderer:** Forward Mobile (untuk Android)
- **Platform Target:** Android Landscape

## Tim

ZapHomies
