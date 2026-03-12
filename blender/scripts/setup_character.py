"""
================================================================================
setup_character.py - Blender Script: Setup Template Karakter Cyber Guardian
================================================================================
Script ini membuat TEMPLATE dasar karakter "Cyber Guardian" di Blender:
- Body (warna biru/cyan, armor futuristik)
- Shield prop
- Basic rig (armature sederhana)
- Action animations template

CARA PAKAI:
1. Buka Blender dengan scene kosong (File > New > General)
2. Hapus default cube
3. Buka Scripting workspace
4. Load script ini dan Run
5. Template karakter akan muncul di viewport

CATATAN:
- Script ini buat TEMPLATE dasar — Anda perlu refine modelnya di Blender
- Armature sudah disiapkan untuk 6 animasi (idle, run, attack, hurt, death, victory)
================================================================================
"""

import bpy
import bmesh
import math


# ============================================================
# HELPER FUNCTIONS
# ============================================================

def clear_scene():
    """Hapus semua object default."""
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.object.delete(use_global=False)
    print("🗑️ Scene cleared")


def new_material(name: str, color: tuple, metallic: float = 0.3, roughness: float = 0.5):
    """Buat material baru dengan warna RGBA."""
    mat = bpy.data.materials.get(name)
    if mat is None:
        mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    if bsdf:
        bsdf.inputs["Base Color"].default_value = (*color, 1.0)
        bsdf.inputs["Metallic"].default_value = metallic
        bsdf.inputs["Roughness"].default_value = roughness
        # Emission untuk efek glow
        if len(color) == 3 and max(color) > 0.8:
            bsdf.inputs["Emission Color"].default_value = (*color, 1.0)
            bsdf.inputs["Emission Strength"].default_value = 0.2
    return mat


def assign_material(obj, mat):
    """Assign material ke object."""
    if obj.data.materials:
        obj.data.materials[0] = mat
    else:
        obj.data.materials.append(mat)


# ============================================================
# CHARACTER BODY PARTS
# ============================================================

def create_guardian_body() -> bpy.types.Object:
    """Buat body utama Guardian (silinder dengan subdivision)."""
    bpy.ops.mesh.primitive_cylinder_add(
        radius=0.35,
        depth=0.9,
        location=(0, 0, 0.45),
        vertices=16
    )
    body = bpy.context.active_object
    body.name = "Guardian_Body"

    # Taper bagian atas untuk bahu yang lebih lebar
    bpy.ops.object.mode_set(mode='EDIT')
    bm = bmesh.from_edit_mesh(body.data)
    for v in bm.verts:
        if v.co.z > 0.3:
            factor = 1.0 + (v.co.z - 0.3) * 0.4
            v.co.x *= factor
            v.co.y *= factor
    bmesh.update_edit_mesh(body.data)
    bpy.ops.object.mode_set(mode='OBJECT')

    # Material
    mat = new_material("Guardian_Armor", (0.05, 0.2, 0.8), metallic=0.7, roughness=0.3)
    assign_material(body, mat)
    return body


def create_guardian_head() -> bpy.types.Object:
    """Buat kepala Guardian (ico sphere dengan helm)."""
    bpy.ops.mesh.primitive_ico_sphere_add(
        radius=0.22,
        location=(0, 0, 1.22),
        subdivisions=3
    )
    head = bpy.context.active_object
    head.name = "Guardian_Head"

    mat = new_material("Guardian_Head", (0.05, 0.15, 0.6), metallic=0.5, roughness=0.4)
    assign_material(head, mat)

    # Visor (plane di depan kepala)
    bpy.ops.mesh.primitive_plane_add(
        size=0.28,
        location=(0, -0.18, 1.22)
    )
    visor = bpy.context.active_object
    visor.name = "Guardian_Visor"
    visor.rotation_euler = (math.pi / 2, 0, 0)
    visor.scale = (1, 0.4, 0.6)
    bpy.ops.object.mode_set(mode='OBJECT')

    visor_mat = new_material("Guardian_Visor", (0.0, 0.9, 1.0), metallic=0.2, roughness=0.0)
    assign_material(visor, visor_mat)

    return head


def create_guardian_arms() -> list:
    """Buat lengan kiri dan kanan Guardian."""
    arms = []
    for side, x_pos in [("L", -0.5), ("R", 0.5)]:
        # Upper arm
        bpy.ops.mesh.primitive_cylinder_add(
            radius=0.1,
            depth=0.4,
            location=(x_pos, 0, 0.75),
            vertices=8
        )
        upper_arm = bpy.context.active_object
        upper_arm.name = f"Guardian_Arm_{side}"
        upper_arm.rotation_euler = (0, math.pi/2, 0) if side == "R" else (0, -math.pi/2, 0)

        # Lower arm
        bpy.ops.mesh.primitive_cylinder_add(
            radius=0.09,
            depth=0.35,
            location=(x_pos * 1.4, 0, 0.5),
            vertices=8
        )
        lower_arm = bpy.context.active_object
        lower_arm.name = f"Guardian_Forearm_{side}"

        mat = new_material("Guardian_Limb", (0.04, 0.15, 0.65), metallic=0.6, roughness=0.4)
        assign_material(upper_arm, mat)
        assign_material(lower_arm, mat)
        arms.extend([upper_arm, lower_arm])

    return arms


def create_guardian_legs() -> list:
    """Buat kaki Guardian."""
    legs = []
    for side, x_pos in [("L", -0.18), ("R", 0.18)]:
        # Thigh
        bpy.ops.mesh.primitive_cylinder_add(
            radius=0.12,
            depth=0.4,
            location=(x_pos, 0, 0.05),
            vertices=8
        )
        thigh = bpy.context.active_object
        thigh.name = f"Guardian_Thigh_{side}"

        # Shin
        bpy.ops.mesh.primitive_cylinder_add(
            radius=0.1,
            depth=0.35,
            location=(x_pos, 0, -0.3),
            vertices=8
        )
        shin = bpy.context.active_object
        shin.name = f"Guardian_Shin_{side}"

        # Boot
        bpy.ops.mesh.primitive_cube_add(
            size=0.25,
            location=(x_pos, -0.05, -0.55)
        )
        boot = bpy.context.active_object
        boot.name = f"Guardian_Boot_{side}"
        boot.scale = (1, 1.3, 0.5)
        bpy.ops.object.transform_apply(scale=True)

        mat_leg = new_material("Guardian_Leg", (0.03, 0.12, 0.5), metallic=0.7, roughness=0.3)
        mat_boot = new_material("Guardian_Boot", (0.02, 0.08, 0.3), metallic=0.8, roughness=0.2)
        assign_material(thigh, mat_leg)
        assign_material(shin, mat_leg)
        assign_material(boot, mat_boot)
        legs.extend([thigh, shin, boot])

    return legs


def create_guardian_shield() -> bpy.types.Object:
    """Buat shield/perisai untuk tangan kiri Guardian."""
    bpy.ops.mesh.primitive_cylinder_add(
        radius=0.25,
        depth=0.05,
        location=(-0.75, -0.1, 0.65),
        vertices=6
    )
    shield = bpy.context.active_object
    shield.name = "Guardian_Shield"
    shield.rotation_euler = (math.pi/3, 0, math.pi/6)

    mat = new_material("Guardian_Shield", (0.0, 0.7, 1.0), metallic=0.9, roughness=0.1)
    assign_material(shield, mat)

    # Rune/emblem di tengah shield
    bpy.ops.mesh.primitive_circle_add(
        radius=0.1,
        location=(-0.78, -0.12, 0.65),
        fill_type='TRIFAN',
        vertices=6
    )
    emblem = bpy.context.active_object
    emblem.name = "Shield_Emblem"
    emblem.rotation_euler = (math.pi/3, 0, math.pi/6)

    emblem_mat = new_material("Shield_Emblem", (0.0, 1.0, 0.8), metallic=0.5, roughness=0.0)
    assign_material(emblem, emblem_mat)

    return shield


def create_energy_sword() -> bpy.types.Object:
    """Buat pedang energi untuk tangan kanan Guardian."""
    # Handle
    bpy.ops.mesh.primitive_cylinder_add(
        radius=0.05,
        depth=0.25,
        location=(0.75, -0.1, 0.5),
        vertices=8
    )
    handle = bpy.context.active_object
    handle.name = "Sword_Handle"
    handle.rotation_euler = (math.pi/4, 0, 0)

    # Blade (energy beam)
    bpy.ops.mesh.primitive_cylinder_add(
        radius=0.03,
        depth=0.6,
        location=(0.78, -0.25, 0.7),
        vertices=6
    )
    blade = bpy.context.active_object
    blade.name = "Sword_Blade"
    blade.rotation_euler = (math.pi/4, 0, 0)

    handle_mat = new_material("Sword_Handle", (0.15, 0.15, 0.15), metallic=0.9, roughness=0.1)
    blade_mat  = new_material("Sword_Blade", (0.0, 0.9, 1.0), metallic=0.2, roughness=0.0)
    assign_material(handle, handle_mat)
    assign_material(blade, blade_mat)

    return handle


# ============================================================
# ARMATURE SETUP
# ============================================================

def create_basic_armature() -> bpy.types.Object:
    """Buat armature dasar untuk rigging karakter."""
    bpy.ops.object.armature_add(location=(0, 0, 0))
    armature = bpy.context.active_object
    armature.name = "Guardian_Armature"

    bpy.ops.object.mode_set(mode='EDIT')
    arm = armature.data
    arm.name = "Guardian_Rig"

    # Hapus default bone
    for bone in arm.edit_bones:
        arm.edit_bones.remove(bone)

    def add_bone(name, head, tail, parent_name=None):
        bone = arm.edit_bones.new(name)
        bone.head = head
        bone.tail = tail
        if parent_name:
            bone.parent = arm.edit_bones.get(parent_name)
            bone.use_connect = False
        return bone

    # Root
    add_bone("Root", (0, 0, 0), (0, 0, 0.1))
    # Spine
    add_bone("Spine", (0, 0, 0), (0, 0, 0.9), "Root")
    add_bone("Chest", (0, 0, 0.6), (0, 0, 0.95), "Spine")
    # Head
    add_bone("Head", (0, 0, 1.0), (0, 0, 1.45), "Chest")
    # Arms
    add_bone("UpperArm_L", (-0.35, 0, 0.85), (-0.7, 0, 0.85), "Chest")
    add_bone("LowerArm_L", (-0.7, 0, 0.85), (-1.0, 0, 0.85), "UpperArm_L")
    add_bone("Hand_L", (-1.0, 0, 0.85), (-1.15, 0, 0.85), "LowerArm_L")
    add_bone("UpperArm_R", (0.35, 0, 0.85), (0.7, 0, 0.85), "Chest")
    add_bone("LowerArm_R", (0.7, 0, 0.85), (1.0, 0, 0.85), "UpperArm_R")
    add_bone("Hand_R", (1.0, 0, 0.85), (1.15, 0, 0.85), "LowerArm_R")
    # Legs
    add_bone("UpperLeg_L", (-0.18, 0, 0.0), (-0.18, 0, -0.4), "Root")
    add_bone("LowerLeg_L", (-0.18, 0, -0.4), (-0.18, 0, -0.75), "UpperLeg_L")
    add_bone("Foot_L", (-0.18, 0, -0.75), (-0.18, -0.15, -0.75), "LowerLeg_L")
    add_bone("UpperLeg_R", (0.18, 0, 0.0), (0.18, 0, -0.4), "Root")
    add_bone("LowerLeg_R", (0.18, 0, -0.4), (0.18, 0, -0.75), "UpperLeg_R")
    add_bone("Foot_R", (0.18, 0, -0.75), (0.18, -0.15, -0.75), "LowerLeg_R")

    bpy.ops.object.mode_set(mode='OBJECT')
    print("  ✅ Armature created with 16 bones")
    return armature


def create_animation_templates(armature_obj: bpy.types.Object):
    """Buat template actions untuk setiap animasi."""
    bpy.context.view_layer.objects.active = armature_obj
    bpy.ops.object.mode_set(mode='POSE')

    animations = {
        "idle": (1, 8),
        "run": (9, 16),
        "attack": (17, 24),
        "hurt": (25, 30),
        "death": (31, 38),
        "victory": (39, 46),
    }

    for anim_name, (start_frame, end_frame) in animations.items():
        # Buat action baru
        action = bpy.data.actions.new(name=anim_name)
        action.frame_range = (start_frame, end_frame)
        print(f"  ✅ Action created: {anim_name} (frames {start_frame}-{end_frame})")

    bpy.ops.object.mode_set(mode='OBJECT')


# ============================================================
# MAIN SETUP
# ============================================================

def setup_guardian_template():
    """Setup template lengkap Cyber Guardian."""
    print(f"\n{'='*60}")
    print(f"🛡️ CYBER GUARDIAN - CHARACTER SETUP")
    print(f"{'='*60}\n")

    # Bersihkan scene
    clear_scene()

    # Buat bagian tubuh
    print("📦 Creating body parts...")
    body = create_guardian_body()
    head = create_guardian_head()
    arms = create_guardian_arms()
    legs = create_guardian_legs()
    shield = create_guardian_shield()
    sword = create_energy_sword()

    # Buat armature
    print("\n🦴 Creating armature...")
    armature = create_basic_armature()

    # Buat animation templates
    print("\n🎬 Creating animation templates...")
    create_animation_templates(armature)

    # Parent semua mesh ke armature
    print("\n🔗 Parenting meshes to armature...")
    all_mesh_parts = [body, head, shield, sword] + arms + legs
    for obj in all_mesh_parts:
        obj.parent = armature

    # Posisikan dan scale keseluruhan
    bpy.ops.object.select_all(action='DESELECT')
    armature.select_set(True)
    bpy.context.view_layer.objects.active = armature

    print(f"\n{'='*60}")
    print(f"✅ Guardian template berhasil dibuat!")
    print(f"\n📝 LANGKAH SELANJUTNYA:")
    print(f"  1. Refine mesh shape di Edit Mode")
    print(f"  2. Tambahkan skin weights di Weight Paint mode")
    print(f"  3. Buat keyframe untuk setiap action animation")
    print(f"  4. Render dan export dengan export_sprite_sheet.py")
    print(f"  5. Import PNG ke Godot sebagai SpriteFrames")
    print(f"{'='*60}\n")


if __name__ == "__main__":
    setup_guardian_template()
