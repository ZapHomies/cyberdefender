"""
================================================================================
setup_monster.py - Blender Script: Setup Template Monster/Virus
================================================================================
Script ini membuat template dasar untuk setiap tipe enemy/virus.
Jalankan dengan parameter yang berbeda untuk setiap jenis monster.

CARA PAKAI:
1. Buka Blender dengan scene kosong
2. Buka Scripting workspace
3. Load script ini
4. Di bagian MAIN, ubah MONSTER_TYPE ke tipe yang diinginkan:
   - "malware"    → Blob merah bergerigi
   - "spyware"    → Makhluk transparan dengan mata banyak
   - "trojan"     → Bentuk kuda besar tersamarkan
   - "worm"       → Cacing panjang bersegmen
   - "ransomware" → Boss besar dengan mahkota enkripsi
5. Run Script
================================================================================
"""

import bpy
import bmesh
import math
import random


# ============================================================
# PILIH MONSTER TYPE
# ============================================================
MONSTER_TYPE = "malware"  # Ganti ke: "spyware", "trojan", "worm", "ransomware"


# ============================================================
# HELPER FUNCTIONS
# ============================================================

def clear_scene():
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.object.delete()
    for block in bpy.data.meshes:
        bpy.data.meshes.remove(block, do_unlink=True)


def new_material(name, color, metallic=0.2, roughness=0.6, emission=0.0):
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes["Principled BSDF"]
    bsdf.inputs["Base Color"].default_value = (*color, 1.0)
    bsdf.inputs["Metallic"].default_value = metallic
    bsdf.inputs["Roughness"].default_value = roughness
    if emission > 0:
        bsdf.inputs["Emission Color"].default_value = (*color, 1.0)
        bsdf.inputs["Emission Strength"].default_value = emission
    return mat


def apply_material(obj, mat):
    if obj.data.materials:
        obj.data.materials[0] = mat
    else:
        obj.data.materials.append(mat)


# ============================================================
# MONSTER CREATORS
# ============================================================

def create_malware():
    """Malware: Blob merah bergerigi dengan tanda X di mata."""
    print("🦠 Creating Malware template...")
    clear_scene()

    # Body (ico sphere yang di-distort)
    bpy.ops.mesh.primitive_ico_sphere_add(radius=0.5, subdivisions=3, location=(0, 0, 0.5))
    body = bpy.context.active_object
    body.name = "Malware"

    # Distort body menjadi tidak beraturan
    bpy.ops.object.mode_set(mode='EDIT')
    bm = bmesh.from_edit_mesh(body.data)
    for v in bm.verts:
        noise_x = random.uniform(-0.15, 0.15)
        noise_y = random.uniform(-0.1, 0.1)
        noise_z = random.uniform(-0.12, 0.12)
        v.co.x += noise_x
        v.co.y += noise_y
        v.co.z += noise_z
    bmesh.update_edit_mesh(body.data)
    bpy.ops.object.mode_set(mode='OBJECT')

    mat = new_material("Malware_Body", (0.9, 0.08, 0.08), roughness=0.7, emission=0.3)
    apply_material(body, mat)

    # Mata kiri dan kanan
    for x_pos in [-0.15, 0.15]:
        bpy.ops.mesh.primitive_uv_sphere_add(radius=0.1, location=(x_pos, -0.42, 0.6))
        eye = bpy.context.active_object
        eye.name = f"Malware_Eye_{x_pos}"
        eye_mat = new_material("Malware_Eye", (1.0, 0.0, 0.0), emission=1.5)
        apply_material(eye, eye_mat)

    # Spikey protrusions
    spike_positions = [
        (0, 0, 1.05), (-0.4, 0, 0.75), (0.4, 0, 0.75),
        (0, -0.4, 0.7), (0.3, -0.3, 0.85)
    ]
    for pos in spike_positions:
        bpy.ops.mesh.primitive_cone_add(radius1=0.06, depth=0.2, location=pos)
        spike = bpy.context.active_object
        spike.name = "Malware_Spike"
        spike_mat = new_material("Malware_Spike", (0.7, 0.0, 0.0), emission=0.2)
        apply_material(spike, spike_mat)

    print("  ✅ Malware template created")


def create_spyware():
    """Spyware: Makhluk seperti ubur-ubur transparan dengan banyak mata."""
    print("👁️ Creating Spyware template...")
    clear_scene()

    # Body utama (transparan/glassy)
    bpy.ops.mesh.primitive_uv_sphere_add(radius=0.45, location=(0, 0, 0.55))
    body = bpy.context.active_object
    body.name = "Spyware"
    body.scale = (1, 1, 0.7)
    bpy.ops.object.transform_apply(scale=True)

    mat = bpy.data.materials.new("Spyware_Body")
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes["Principled BSDF"]
    bsdf.inputs["Base Color"].default_value = (0.5, 0.0, 0.8, 1.0)
    bsdf.inputs["Metallic"].default_value = 0.1
    bsdf.inputs["Roughness"].default_value = 0.0
    bsdf.inputs["Transmission Weight"].default_value = 0.7
    bsdf.inputs["IOR"].default_value = 1.45
    bsdf.inputs["Emission Color"].default_value = (0.4, 0.0, 0.7, 1.0)
    bsdf.inputs["Emission Strength"].default_value = 0.5
    apply_material(body, mat)

    # Banyak mata kecil di body
    eye_positions = [
        (-0.2, -0.38, 0.65), (0.2, -0.38, 0.65), (0, -0.42, 0.5),
        (-0.3, -0.28, 0.4), (0.3, -0.28, 0.4), (0, -0.35, 0.8)
    ]
    for pos in eye_positions:
        bpy.ops.mesh.primitive_uv_sphere_add(radius=0.06, location=pos)
        eye = bpy.context.active_object
        eye_mat = new_material("Spyware_Eye", (1.0, 0.6, 0.0), emission=2.0)
        apply_material(eye, eye_mat)

    # Tentakel bawah
    for i, angle in enumerate([0, 72, 144, 216, 288]):
        x = math.cos(math.radians(angle)) * 0.3
        y = math.sin(math.radians(angle)) * 0.3
        bpy.ops.mesh.primitive_cylinder_add(
            radius=0.04, depth=0.4,
            location=(x, y, 0.15)
        )
        tentacle = bpy.context.active_object
        tentacle.rotation_euler = (math.radians(15), 0, math.radians(angle))
        tentacle_mat = new_material("Spyware_Tentacle", (0.35, 0.0, 0.55), emission=0.2)
        apply_material(tentacle, tentacle_mat)

    print("  ✅ Spyware template created")


def create_worm():
    """Worm: Cacing panjang bersegmen."""
    print("🐛 Creating Worm template...")
    clear_scene()

    # Segmen-segmen tubuh
    num_segments = 8
    segment_radius = 0.2
    segment_positions = []
    for i in range(num_segments):
        x = i * 0.3 - (num_segments * 0.15)
        z = math.sin(i * 0.8) * 0.1 + 0.2
        segment_positions.append((x, 0, z))

    for i, pos in enumerate(segment_positions):
        r = segment_radius * (1 - i * 0.04)  # Mengecil ke ekor
        bpy.ops.mesh.primitive_uv_sphere_add(radius=r, location=pos)
        seg = bpy.context.active_object
        seg.name = f"Worm_Segment_{i}"

        color_factor = i / num_segments
        color = (0.0, 0.7 - color_factor * 0.3, 0.1 + color_factor * 0.2)
        mat = new_material(f"Worm_Seg_{i}", color, emission=0.2)
        apply_material(seg, mat)

    # Kepala lebih besar
    head_pos = segment_positions[0]
    bpy.ops.mesh.primitive_uv_sphere_add(radius=0.28, location=head_pos)
    head = bpy.context.active_object
    head.name = "Worm_Head"
    head_mat = new_material("Worm_Head", (0.0, 0.85, 0.2), emission=0.5)
    apply_material(head, head_mat)

    # Mata
    bpy.ops.mesh.primitive_uv_sphere_add(radius=0.08, location=(head_pos[0] - 0.35, -0.18, head_pos[2] + 0.1))
    eye = bpy.context.active_object
    eye_mat = new_material("Worm_Eye", (1.0, 0.0, 0.0), emission=2.0)
    apply_material(eye, eye_mat)

    print("  ✅ Worm template created")


def create_ransomware():
    """Ransomware: Boss besar dengan mahkota dan aura merah."""
    print("💀 Creating Ransomware BOSS template...")
    clear_scene()

    # Body utama — lebih besar (boss)
    bpy.ops.mesh.primitive_uv_sphere_add(radius=0.7, location=(0, 0, 0.7), segments=32, ring_count=16)
    body = bpy.context.active_object
    body.name = "Ransomware"
    body.scale = (1, 1, 1.1)
    bpy.ops.object.transform_apply(scale=True)

    body_mat = new_material("Ransomware_Body", (0.9, 0.0, 0.2), metallic=0.4, roughness=0.4, emission=0.5)
    apply_material(body, body_mat)

    # Mahkota (crown) dari padlock/lock shapes
    crown_angles = [0, 60, 120, 180, 240, 300]
    for angle in crown_angles:
        x = math.cos(math.radians(angle)) * 0.5
        y = math.sin(math.radians(angle)) * 0.5
        bpy.ops.mesh.primitive_cylinder_add(radius=0.08, depth=0.3, location=(x, y, 1.55))
        crown_spike = bpy.context.active_object
        crown_spike.name = "Ransomware_CrownSpike"
        crown_mat = new_material("Ransomware_Crown", (1.0, 0.8, 0.0), metallic=0.9, roughness=0.1, emission=0.8)
        apply_material(crown_spike, crown_mat)

    # Mata yang bersinar
    for x_pos in [-0.22, 0.22]:
        bpy.ops.mesh.primitive_uv_sphere_add(radius=0.12, location=(x_pos, -0.62, 0.85))
        eye = bpy.context.active_object
        eye.name = f"Ransomware_Eye"
        eye_mat = new_material("Ransomware_Eye", (1.0, 1.0, 0.0), emission=3.0)
        apply_material(eye, eye_mat)

    # Aura/glow particles represented as small spheres around body
    for i in range(12):
        angle = i * 30
        radius = 0.85
        x = math.cos(math.radians(angle)) * radius
        y = math.sin(math.radians(angle)) * radius
        z = random.uniform(0.2, 1.2)
        bpy.ops.mesh.primitive_uv_sphere_add(radius=0.06, location=(x, y, z))
        aura = bpy.context.active_object
        aura_mat = new_material(f"Aura_{i}", (1.0, 0.0, 0.1), emission=2.5)
        apply_material(aura, aura_mat)

    print("  ✅ Ransomware BOSS template created")


# ============================================================
# SHARED ANIMATION SETUP
# ============================================================

def setup_enemy_animations():
    """Buat action template untuk enemy."""
    animations = {
        "idle": (1, 8),
        "attack": (9, 16),
        "hurt": (17, 22),
        "death": (23, 30),
    }
    for anim_name, (start, end) in animations.items():
        action = bpy.data.actions.new(name=f"{MONSTER_TYPE}_{anim_name}")
        action.frame_range = (start, end)
        print(f"  ✅ Action: {anim_name} (frames {start}-{end})")


# ============================================================
# MAIN
# ============================================================

def setup_monster(monster_type: str):
    """Setup monster berdasarkan tipe."""
    creators = {
        "malware": create_malware,
        "spyware": create_spyware,
        "worm": create_worm,
        "ransomware": create_ransomware,
    }

    if monster_type not in creators:
        print(f"❌ Monster type tidak dikenal: {monster_type}")
        print(f"   Pilihan: {list(creators.keys())}")
        return

    print(f"\n{'='*60}")
    print(f"👾 CYBER GUARDIAN - MONSTER SETUP: {monster_type.upper()}")
    print(f"{'='*60}\n")

    creators[monster_type]()
    setup_enemy_animations()

    print(f"\n{'='*60}")
    print(f"✅ {monster_type.upper()} template siap!")
    print(f"\n📝 LANGKAH SELANJUTNYA:")
    print(f"  1. Refine mesh di Edit Mode")
    print(f"  2. Tambahkan material detail (textures, bump maps)")
    print(f"  3. Buat keyframe animasi di setiap action")
    print(f"  4. Export dengan export_sprite_sheet.py:")
    print(f"     CHARACTER_NAME = '{monster_type}'")
    print(f"     CATEGORY = 'enemies'")
    print(f"{'='*60}\n")


if __name__ == "__main__":
    setup_monster(MONSTER_TYPE)
