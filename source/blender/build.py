"""Rebuild the editable Blender file from the two sets of print meshes."""

import sys
from pathlib import Path

import bpy
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))

# Only run in the background process launched by render.py.
if not bpy.app.background or "--" not in sys.argv:
    raise RuntimeError("Run 'python3 source/blender/render.py build' from a shell.")
destination = Path(sys.argv[sys.argv.index("--") + 1]).resolve()
bpy.ops.wm.read_factory_settings(use_empty=True)

from airflow import RAY, airflow
from animation import animation
from render import EXTRA_SCENES, GALLERY
from studio import begin, cabinet, dock, floor, group, laptop, lead, view

FULL_DOCK = {
    "assembled": (-0.66, 1, 0.52),
    "reverse": (0.68, -1, 0.46),
    "exploded": (-0.38, 1, 0.42),
}


def product(key):
    with group("Dock"):
        parts = dock(explode=key == "exploded", uncap=18 if key == "saddle" else 0)
    floor(-16)
    if key in FULL_DOCK:
        view(FULL_DOCK[key], objects=parts, aspect=1.23)
    elif key == "retainer":
        view((-0.88, 1, 0.28), (-23, 19, 236), 108)
    elif key == "track":
        view((-0.54, 1, 0.84), (-166, 28, 7), 346, aspect=1.9)
    else:
        with group("USB-C"):
            lead(tied=key == "clamp")
        view(
            (-0.70, 1, 0.76),
            (16, 32, 189 if key == "saddle" else 180),
            104 if key == "saddle" else 88,
        )


def installed(scene, parts):
    key = scene.name
    scene.cycles.transparent_max_bounces = 12
    with group("Airflow"):
        airflow()
    if key.startswith("Dock-airflow-"):
        scene.render.image_settings.compression = 60
        view(RAY, (-150, 25, 162), 790, aspect=4 / 3 if key.endswith("4x3") else 3 / 4)
        return
    scene.cycles.samples = 32
    scene.cycles.adaptive_threshold = 0.02
    scene.render.image_settings.compression = 65
    height = view(RAY, objects=parts, pad=1.11)
    if key.startswith("social-"):
        scene.render.resolution_x = 1280
        scene.render.resolution_y = 640
        scene.render.image_settings.compression = 95
        ratio, dx, dy = (1.09, -0.05, 0) if key == "social-full" else (0.865, -0.065, -0.038)
        cam = scene.camera
        cam.data.ortho_scale = 2 * ratio * height
        cam.location += cam.rotation_euler.to_quaternion() @ Vector((height * dx, height * dy, 0))


def mounted(scene):
    key = scene.name
    port = "hingeward" if key == "upper-port" else "frontward"
    with group("Dock"):
        dock(port=port)
    with group("USB-C"):
        lead(port)
    with group("Cabinet"):
        parts = cabinet()
        floor(-79)
    if key != "empty":
        slide = {"sliding": 88, "lower-port": 14, "upper-port": 14}.get(key, 0)
        with group("MacBook"):
            laptop(slide, port)
    if key == "installed" or key in EXTRA_SCENES:
        installed(scene, parts)
    elif key == "empty":
        view((-0.73, 1, 0.45), objects=parts, pad=1.11)
    elif key in ("sliding", "side"):
        view(
            (-0.18, 1, 0.20),
            (-190 if key == "sliding" else -160, 23, 121),
            574 if key == "sliding" else 508,
        )
    elif key == "gap":
        view((-1, 0.175, 0.42), (-210, 24, 122), 454, aspect=1.06)
    else:
        view((0.75, 1, 0.245), (3, 29, 201), 204)


def build():
    film = animation()
    for key in (*GALLERY, *EXTRA_SCENES):
        scene = begin(key)
        if key in FULL_DOCK or key in ("retainer", "track", "clamp", "saddle"):
            product(key)
        else:
            mounted(scene)
        bpy.ops.object.select_all(action="DESELECT")
    bpy.context.window.scene = film
    bpy.ops.object.select_all(action="DESELECT")
    # Keep the local home directory out of the Shading workspace's file browser.
    for screen in bpy.data.screens:
        for area in screen.areas:
            for space in area.spaces:
                if space.type == "FILE_BROWSER" and space.params:
                    # Blender serializes the whole fixed-size field, including trailing bytes.
                    space.params.directory = b"/" * len(space.params.directory)
                    space.params.directory = b"//"
    for area in bpy.context.screen.areas:
        if area.type == "VIEW_3D":
            space = area.spaces.active
            space.region_3d.view_perspective = "CAMERA"
            space.shading.color_type = "MATERIAL"
            space.overlay.show_overlays = False
    destination.parent.mkdir(parents=True, exist_ok=True)
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=str(destination), compress=True, relative_remap=False)


build()
