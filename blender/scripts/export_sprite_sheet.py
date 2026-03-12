"""
================================================================================
export_sprite_sheet.py - Blender Script: Export Sprite Sheet ke Godot
================================================================================
Script ini mengekspor animasi karakter dari Blender sebagai sprite sheet PNG
yang langsung bisa digunakan di Godot sebagai SpriteFrames.

CARA PAKAI:
1. Buka Blender
2. Pilih karakter yang ingin diekspor
3. Buka Scripting workspace
4. Paste script ini dan jalankan (Run Script)
5. Sprite sheet akan muncul di output_dir yang ditentukan

REQUIREMENTS:
- Blender 4.x
- Karakter sudah punya actions/NLA strips untuk setiap animasi
================================================================================
"""

import bpy
import os
import math
from pathlib import Path


# ============================================================
# KONFIGURASI — Sesuaikan dengan kebutuhan Anda
# ============================================================

# Output directory (sesuaikan dengan lokasi project Godot Anda)
OUTPUT_DIR = r"C:\laragon\www\PKL\cyber_guardian\assets\sprites"

# Resolusi render per frame
FRAME_WIDTH  = 128   # Lebar satu frame sprite (pixel)
FRAME_HEIGHT = 128   # Tinggi satu frame sprite (pixel)

# Konfigurasi animasi yang akan diekspor
# Format: "nama_animasi": (frame_start, frame_end)
ANIMATIONS = {
    "idle":    (1,  8),
    "run":     (9,  16),
    "attack":  (17, 24),
    "hurt":    (25, 30),
    "death":   (31, 38),
    "victory": (39, 46),
}

# Jumlah kolom dalam sprite sheet (baris dihitung otomatis)
COLUMNS = 8


# ============================================================
# SCRIPT UTAMA
# ============================================================

def setup_render_settings():
    """Setup render settings untuk sprite sheet."""
    scene = bpy.context.scene
    render = scene.render

    # Resolusi per frame
    render.resolution_x = FRAME_WIDTH
    render.resolution_y = FRAME_HEIGHT
    render.resolution_percentage = 100

    # Transparent background
    render.film_transparent = True
    render.image_settings.file_format = 'PNG'
    render.image_settings.color_mode = 'RGBA'

    print(f"[Setup] Render: {FRAME_WIDTH}x{FRAME_HEIGHT}px, transparent background ✅")


def render_animation_frames(anim_name: str, frame_start: int, frame_end: int, output_dir: str) -> list:
    """Render semua frame dari satu animasi."""
    scene = bpy.context.scene
    frames = []

    # Buat temp folder untuk frames
    temp_dir = os.path.join(output_dir, "temp_frames", anim_name)
    os.makedirs(temp_dir, exist_ok=True)

    print(f"\n[Render] Animasi: {anim_name} (frame {frame_start}-{frame_end})")

    for frame_num in range(frame_start, frame_end + 1):
        scene.frame_set(frame_num)
        frame_index = frame_num - frame_start

        # Path output frame
        frame_path = os.path.join(temp_dir, f"frame_{frame_index:03d}.png")
        scene.render.filepath = frame_path

        # Render frame
        bpy.ops.render.render(write_still=True)
        frames.append(frame_path)
        print(f"  ✅ Frame {frame_index + 1}/{frame_end - frame_start + 1} rendered")

    return frames


def create_sprite_sheet(frames: list, output_path: str, cols: int) -> bool:
    """Gabungkan frame-frame menjadi sprite sheet menggunakan Blender node compositor."""
    if not frames:
        print("❌ Tidak ada frame untuk digabungkan!")
        return False

    total_frames = len(frames)
    rows = math.ceil(total_frames / cols)

    sheet_width  = FRAME_WIDTH  * cols
    sheet_height = FRAME_HEIGHT * rows

    print(f"\n[SpriteSheet] Membuat sheet {sheet_width}x{sheet_height}px ({cols}x{rows})")

    # Buat image baru di Blender
    sheet_name = Path(output_path).stem
    if sheet_name in bpy.data.images:
        bpy.data.images.remove(bpy.data.images[sheet_name])

    sheet_image = bpy.data.images.new(
        sheet_name,
        width=sheet_width,
        height=sheet_height,
        alpha=True
    )

    # Inisialisasi pixel array (RGBA, float)
    pixels = [0.0] * (sheet_width * sheet_height * 4)

    # Copy pixels dari setiap frame ke posisi yang benar
    for i, frame_path in enumerate(frames):
        row_idx = i // cols
        col_idx = i % cols

        # Load frame image
        if frame_path in bpy.data.images:
            bpy.data.images.remove(bpy.data.images[frame_path])

        frame_img = bpy.data.images.load(frame_path)
        frame_pixels = list(frame_img.pixels)

        # Hitung offset dalam sprite sheet
        # Blender menggunakan koordinat bottom-left
        dest_x = col_idx * FRAME_WIDTH
        dest_y = (rows - 1 - row_idx) * FRAME_HEIGHT  # Flip vertikal

        # Copy pixel per baris
        for py in range(FRAME_HEIGHT):
            src_row_start = py * FRAME_WIDTH * 4
            dst_row_start = ((dest_y + py) * sheet_width + dest_x) * 4

            pixels[dst_row_start:dst_row_start + FRAME_WIDTH * 4] = \
                frame_pixels[src_row_start:src_row_start + FRAME_WIDTH * 4]

        # Hapus frame dari memory
        bpy.data.images.remove(frame_img)

    # Apply pixels ke sheet image
    sheet_image.pixels = pixels
    sheet_image.filepath_raw = output_path
    sheet_image.file_format = 'PNG'
    sheet_image.save()

    print(f"✅ Sprite sheet tersimpan: {output_path}")
    return True


def cleanup_temp_frames(anim_name: str, output_dir: str):
    """Hapus frame sementara setelah sprite sheet dibuat."""
    import shutil
    temp_dir = os.path.join(output_dir, "temp_frames", anim_name)
    if os.path.exists(temp_dir):
        shutil.rmtree(temp_dir)
        print(f"🗑️ Temp frames dibersihkan: {anim_name}")


def export_character_sprite_sheet(character_name: str, category: str = "characters"):
    """Export semua animasi karakter sebagai sprite sheet terpisah."""
    out_dir = os.path.join(OUTPUT_DIR, category, character_name)
    os.makedirs(out_dir, exist_ok=True)

    print(f"\n{'='*60}")
    print(f"🎨 Exporting: {character_name.upper()}")
    print(f"📁 Output: {out_dir}")
    print(f"{'='*60}")

    setup_render_settings()

    exported = []
    for anim_name, (frame_start, frame_end) in ANIMATIONS.items():
        # Render frames
        frames = render_animation_frames(anim_name, frame_start, frame_end, out_dir)

        # Buat sprite sheet
        sheet_path = os.path.join(out_dir, f"{character_name}_{anim_name}.png")
        success = create_sprite_sheet(frames, sheet_path, COLUMNS)

        if success:
            exported.append(anim_name)

        # Cleanup temp
        cleanup_temp_frames(anim_name, out_dir)

    print(f"\n{'='*60}")
    print(f"✅ Export selesai! {len(exported)}/{len(ANIMATIONS)} animasi terekspor")
    print(f"📁 Lokasi: {out_dir}")
    print(f"{'='*60}\n")

    return exported


def generate_godot_import_hint(character_name: str, category: str = "characters") -> str:
    """Generate text hints untuk setup SpriteFrames di Godot."""
    lines = [
        f"# Godot SpriteFrames Setup untuk {character_name}",
        f"# Salin path ini ke AnimatedSprite2D di Godot Editor:",
        "",
    ]

    out_dir_rel = f"res://assets/sprites/{category}/{character_name}/"
    for anim_name in ANIMATIONS.keys():
        frame_start, frame_end = ANIMATIONS[anim_name]
        frame_count = frame_end - frame_start + 1
        lines.append(f"# {anim_name}: {out_dir_rel}{character_name}_{anim_name}.png ({frame_count} frames)")

    return "\n".join(lines)


# ============================================================
# MAIN EXECUTION
# ============================================================

if __name__ == "__main__":
    # Ganti dengan nama karakter Anda
    CHARACTER_NAME = "guardian"  # Untuk player character
    # CHARACTER_NAME = "malware"  # Untuk enemy

    CATEGORY = "characters"  # atau "enemies"

    result = export_character_sprite_sheet(CHARACTER_NAME, CATEGORY)

    # Print Godot import hints
    hint = generate_godot_import_hint(CHARACTER_NAME, CATEGORY)
    print("\n" + hint)

    if not result:
        print("⚠️ Gagal mengekspor. Pastikan objek sudah dipilih dan actions sudah dikonfigurasi.")
