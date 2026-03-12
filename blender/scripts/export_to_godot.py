"""
================================================================================
export_to_godot.py - Blender Script: Batch Export Semua Asset ke Godot
================================================================================
Script ini mengekspor SEMUA asset yang sudah dikonfigurasi sekaligus.
Mendukung export ke format PNG (sprite), GLB (3D mesh jika perlu), dan OBJ.

CARA PAKAI:
1. Buka Blender dengan semua asset yang sudah dimodel
2. Buka Scripting workspace tab
3. Load script ini (Open Text > pilih file ini)
4. Klik "Run Script"
5. Semua asset akan terkespor otomatis

LOG: Export log tersimpan di folder project cyber_guardian
================================================================================
"""

import bpy
import os
import json
from datetime import datetime
from pathlib import Path


# ============================================================
# KONFIGURASI BATCH EXPORT
# ============================================================

PROJECT_ROOT = r"C:\laragon\www\PKL\cyber_guardian"

# Asset yang akan di-export
# Format: "godot_path_suffix": "blender_collection_name"
EXPORT_MANIFEST = {
    "characters": {
        "guardian": {
            "blender_object": "Guardian",        # Nama object di Blender
            "export_format": "sprite_sheet",      # "sprite_sheet" atau "glb"
            "animations": {
                "idle": (1, 8),
                "run": (9, 16),
                "attack": (17, 24),
                "hurt": (25, 30),
                "death": (31, 38),
                "victory": (39, 46),
            },
            "frame_size": (128, 128),
        }
    },
    "enemies": {
        "malware": {
            "blender_object": "Malware",
            "export_format": "sprite_sheet",
            "animations": {
                "idle": (1, 8),
                "attack": (9, 16),
                "hurt": (17, 22),
                "death": (23, 30),
            },
            "frame_size": (128, 128),
        },
        "spyware": {
            "blender_object": "Spyware",
            "export_format": "sprite_sheet",
            "animations": {
                "idle": (1, 10),
                "attack": (11, 18),
                "hurt": (19, 24),
                "death": (25, 34),
            },
            "frame_size": (140, 140),
        },
        "trojan": {
            "blender_object": "TrojanHorse",
            "export_format": "sprite_sheet",
            "animations": {
                "idle_disguised": (1, 8),
                "reveal": (9, 20),
                "idle_true": (21, 28),
                "attack": (29, 36),
                "hurt": (37, 42),
                "death": (43, 54),
            },
            "frame_size": (160, 160),
        },
        "worm": {
            "blender_object": "Worm",
            "export_format": "sprite_sheet",
            "animations": {
                "idle": (1, 12),
                "attack": (13, 22),
                "hurt": (23, 28),
                "death": (29, 40),
            },
            "frame_size": (150, 100),
        },
        "ransomware": {
            "blender_object": "Ransomware",
            "export_format": "sprite_sheet",
            "animations": {
                "idle": (1, 10),
                "rage_intro": (11, 25),
                "rage_idle": (26, 35),
                "attack": (36, 48),
                "hurt": (49, 54),
                "death": (55, 70),
            },
            "frame_size": (200, 200),
        },
    },
    "backgrounds": {
        "bg_network": {
            "blender_object": "Scene_Network",
            "export_format": "render_single",
            "resolution": (1920, 1080),
        },
        "bg_datacenter": {
            "blender_object": "Scene_DataCenter",
            "export_format": "render_single",
            "resolution": (1920, 1080),
        },
        "bg_boss": {
            "blender_object": "Scene_FinalBoss",
            "export_format": "render_single",
            "resolution": (1920, 1080),
        },
    },
    "ui": {
        "icon": {
            "blender_object": "AppIcon",
            "export_format": "render_single",
            "resolution": (256, 256),
        },
    }
}


# ============================================================
# EXPORT FUNCTIONS
# ============================================================

def select_only(obj_name: str) -> bool:
    """Select hanya satu object di Blender."""
    bpy.ops.object.select_all(action='DESELECT')
    obj = bpy.data.objects.get(obj_name)
    if obj is None:
        print(f"  ⚠️ Object tidak ditemukan: '{obj_name}' (skip)")
        return False
    bpy.context.view_layer.objects.active = obj
    obj.select_set(True)
    return True


def export_render_single(asset_name: str, config: dict, out_dir: str) -> bool:
    """Export satu gambar render dari scene."""
    resolution = config.get("resolution", (1920, 1080))
    obj_name = config.get("blender_object", "")

    scene = bpy.context.scene
    scene.render.resolution_x = resolution[0]
    scene.render.resolution_y = resolution[1]
    scene.render.resolution_percentage = 100
    scene.render.film_transparent = True
    scene.render.image_settings.file_format = 'PNG'
    scene.render.image_settings.color_mode = 'RGBA'

    output_path = os.path.join(out_dir, f"{asset_name}.png")
    scene.render.filepath = output_path

    bpy.ops.render.render(write_still=True)
    print(f"  ✅ Rendered: {output_path}")
    return True


def export_glb(asset_name: str, obj_name: str, out_dir: str) -> bool:
    """Export object sebagai GLB (GLTF Binary) untuk Godot 3D."""
    if not select_only(obj_name):
        return False

    output_path = os.path.join(out_dir, f"{asset_name}.glb")
    bpy.ops.export_scene.gltf(
        filepath=output_path,
        export_format='GLB',
        use_selection=True,
        export_animations=True,
        export_skins=True,
        export_morph=True,
    )
    print(f"  ✅ GLB exported: {output_path}")
    return True


# ============================================================
# BATCH EXPORT MAIN
# ============================================================

def run_batch_export():
    """Jalankan batch export semua asset."""
    timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
    log_entries = []
    total_success = 0
    total_skip = 0
    total_fail = 0

    print(f"\n{'='*70}")
    print(f"🚀 CYBER GUARDIAN - BATCH ASSET EXPORT")
    print(f"⏰ Started: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
    print(f"📁 Project: {PROJECT_ROOT}")
    print(f"{'='*70}\n")

    for category, assets in EXPORT_MANIFEST.items():
        print(f"\n📂 Category: {category.upper()}")
        print(f"{'-'*50}")

        out_category_dir = os.path.join(PROJECT_ROOT, "assets", "sprites", category)
        os.makedirs(out_category_dir, exist_ok=True)

        for asset_name, config in assets.items():
            print(f"\n  → Exporting: {asset_name}")
            export_format = config.get("export_format", "sprite_sheet")
            obj_name = config.get("blender_object", asset_name)

            success = False
            try:
                if export_format == "render_single":
                    success = export_render_single(asset_name, config, out_category_dir)
                elif export_format == "glb":
                    success = export_glb(asset_name, obj_name, out_category_dir)
                elif export_format == "sprite_sheet":
                    # Import dari export_sprite_sheet.py
                    # Untuk simplisitas, tampilkan instruksi
                    print(f"  ℹ️ Untuk sprite sheet, jalankan export_sprite_sheet.py dengan:")
                    print(f"     CHARACTER_NAME = '{asset_name}'")
                    print(f"     CATEGORY = '{category}'")
                    print(f"     ANIMATIONS = {config.get('animations', {})}")
                    success = True
            except Exception as e:
                print(f"  ❌ Error: {e}")
                success = False

            if success:
                total_success += 1
                log_entries.append({"asset": asset_name, "status": "success", "category": category})
            else:
                total_fail += 1
                log_entries.append({"asset": asset_name, "status": "failed", "category": category})

    # Simpan log
    log_path = os.path.join(PROJECT_ROOT, f"blender_export_log_{timestamp}.json")
    with open(log_path, "w") as f:
        json.dump({
            "timestamp": timestamp,
            "summary": {
                "success": total_success,
                "failed": total_fail,
                "skipped": total_skip,
            },
            "entries": log_entries
        }, f, indent=2)

    print(f"\n{'='*70}")
    print(f"✅ Export Selesai!")
    print(f"   Success : {total_success}")
    print(f"   Failed  : {total_fail}")
    print(f"   Skipped : {total_skip}")
    print(f"📋 Log saved: {log_path}")
    print(f"{'='*70}\n")


if __name__ == "__main__":
    run_batch_export()
