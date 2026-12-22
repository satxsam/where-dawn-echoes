"""Render the story cast from the two saved rigs, without saving over either one."""

import sys
from math import radians as rad, sin, cos, tau
from pathlib import Path
import bpy
from mathutils import Vector
from bpy_extras.object_utils import world_to_camera_view
import json

base = Path(__file__).resolve().parent
sys.path.insert(0, str(base))
from shading import cel

s = bpy.context.scene
dst = base / "renders" / "story"
dst.mkdir(exist_ok=True, parents=True)
cam = s.camera
s.render.resolution_x = 512
s.render.resolution_y = 392
s.render.resolution_percentage = 100
s.render.film_transparent = True
s.render.use_persistent_data = True
s.render.image_settings.file_format = "PNG"
s.render.image_settings.color_mode = "RGBA"
s.cycles.samples = 5
cam.data.type = "ORTHO"
cam.data.ortho_scale = 8.5
cam.location = (6, -18, 4.3)
cam.rotation_euler = (
    (Vector((0.16, 0, 2.38)) - cam.location).to_track_quat("-Z", "Y").to_euler()
)
bpy.context.view_layer.update()


def render(label, frame, pivot):
    bpy.context.view_layer.update()
    rig = next(
        o
        for o in s.objects
        if o.type == "ARMATURE"
        and (o.get("actor") == "spirit" or o.name.startswith("OWL"))
    )
    action = rig.animation_data.action
    rig.animation_data.action = None
    uv = world_to_camera_view(s, cam, Vector(pivot))
    (dst / (label + ".json")).write_text(
        json.dumps([round(uv.x * 512), round((1 - uv.y) * 392)])
    )
    s.render.filepath = str(dst / f"{label}-{frame:02}.png")
    bpy.ops.render.render(write_still=True)
    rig.animation_data.action = action


def guardian():
    rig = next(o for o in s.objects if o.type == "ARMATURE")
    bones = rig.pose.bones
    cel()
    for n in range(15):
        s.frame_set(332 + 2 * n)
        render("listen", n, (0, 0, 0))
    # The children hang their boots over a roof. Remove the sword, pauldrons
    # and gilding. Lower their shoulders and shorten the mantle feathers.
    for o in s.objects:
        if o.parent_bone == "Rapier" or o.name.startswith(
            (
                "Pauldron",
                "Greave rim",
                "Buckle",
                "Breast braid",
                "Gilt pinion",
                "Knee",
                "Brow",
            )
        ):
            o.hide_render = True
        if o.name.startswith("Mantle"):
            for v in o.data.vertices:
                v.co.x = -0.25 + (v.co.x + 0.25) * 0.77
    for kid in ("red", "sea"):
        if kid == "sea":
            for m in bpy.data.materials:
                if not m.name.startswith(
                    (
                        "Vermilion",
                        "Carmine",
                        "Night watch",
                        "Indigo",
                        "Blue steel",
                        "Fire opal",
                    )
                ):
                    continue
                scarf = m.name.startswith(("Vermilion", "Carmine"))
                eye = m.name.startswith("Fire opal")
                for node in m.node_tree.nodes:
                    if node.type == "TEX_IMAGE":
                        node.image = None
                        # Bypass the woven red image on the green sibling.
                        em = next(x for x in m.node_tree.nodes if x.type == "EMISSION")
                        ramp = next(
                            x for x in m.node_tree.nodes if x.type == "VALTORGB"
                        )
                        m.node_tree.links.new(ramp.outputs[0], em.inputs[0])
                    if node.type == "VALTORGB":
                        for i, stop in enumerate(node.color_ramp.elements):
                            color = (
                                (0.05, 0.68, 0.59)
                                if scarf
                                else (
                                    (0.02, 0.32, 0.39) if eye else (0.012, 0.155, 0.21)
                                )
                            )
                            stop.color = (
                                *[c * (0.37, 0.80, 1.25)[i] for c in color],
                                1.0,
                            )
        for j in range(24):
            s.frame_set(1 + 2 * j)
            turn = j * tau / 24
            nod = max(0, sin(turn))
            bones["Head"].scale = (1.15,) * 3 if kid == "red" else (1.21,) * 3
            bones["Head"].rotation_euler.z = rad(11 - 8 * nod)
            bones["Head"].rotation_euler.y = rad(-15 * nod + 2 * cos(turn))
            bones["Blink"].scale.z = (
                0.1 if j == 17 else (0.56 if j in [16, 18] else 1.0)
            )
            bones["Chest"].rotation_euler.y = rad(5.0 - 6 * nod)
            for sign, side in [(-1, "R"), (1, "L")]:
                bones["Thigh." + side].rotation_euler.y = rad(-85)
                bones["Shin." + side].rotation_euler.y = rad(75 + 15 * sign * sin(turn))
                bones["Boot." + side].rotation_euler.y = rad(5)
                bones["Arm." + side].rotation_euler.y = rad(-18 - 9 * nod)
                bones["Elbow." + side].rotation_euler.y = rad(-44)
            render(kid, j, (0, 0, 1.04))


def spirit():
    actors = {o["actor"]: o for o in s.objects if o.type == "ARMATURE" and "actor" in o}
    rig = actors["spirit"]
    for other in actors.values():
        other.users_collection[0].hide_render = other != rig
    rig.location = (0, 0, 0)
    cam.data.ortho_scale = 8.2
    cam.location = (14, -8, 3.6)
    cam.rotation_euler = (
        (Vector((0, 0, 1.25)) - cam.location).to_track_quat("-Z", "Y").to_euler()
    )
    cel()
    for i in range(16):
        s.frame_set(i + 1)
        render("spirit", i, (0, 0, 1.25))
    for i in range(10):
        s.frame_set(1)
        for b in rig.pose.bones:
            if b.name.startswith(("Wing", "Tip")):
                sign = 1 if b.head.y > 0 else -1
                b.rotation_euler = (
                    (rad(-30 * sign), 0, rad(67 * sign))
                    if b.name.startswith("Wing")
                    else (rad(12 * sign), 0, rad(5 * sign))
                )
            if b.name == "Mask":
                b.rotation_euler.y = rad(7 * sin(tau * i / 10))
                b.rotation_euler.z = rad(18 * cos(tau * i / 10))
        render("perch", i, (0, 0, 1.25))


if any(o.name.startswith("OWL") for o in s.objects):
    guardian()
else:
    spirit()
