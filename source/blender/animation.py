"""Build the 10-second slide-in animation with native Blender keyframes."""

import bpy
from airflow import airflow
from studio import (
    S,
    begin,
    cabinet,
    camera,
    dock,
    ease,
    floor,
    group,
    laptop,
    lead,
    link,
)


def shot(frame):
    if frame < 80:
        # Ramp up smoothly, run down the track, keep moving through the macro cut.
        t = frame / 80
        q = ease(t)
        # Cubic Hermite with nonzero speed on exit
        s = 258 - 223 * q + 35 * (t * t - t * t * t)
        return (
            s,
            (-0.333 + 0.29 * q, 1, 0.273 - 0.1 * q),
            (-266 + 96 * q, 22, 127 - q),
            741 - 217 * q,
        )
    if frame < 136:
        t = (frame - 80) / 55
        q = ease(t)
        s = 35 * (1 - q) - 24.06 * t * (1 - t) ** 2
        return (
            s,
            (0.55 + 0.125 * q, 1, 0.5 - 0.075 * q),
            (-7 + 12 * q, 32, 198 - 1 * q),
            191 - 14 * q,
        )
    return 0, (-0.73, 1, 0.45), (-152, -30, 129), 772


def animation():
    scene = begin("animation")
    scene.render.resolution_x = 1440
    scene.render.resolution_y = 1080
    scene.render.fps = 24
    scene.render.fps_base = 1
    scene.frame_start = 1
    scene.frame_end = 240
    scene.render.image_settings.compression = 15
    scene.render.use_persistent_data = True
    scene.cycles.max_bounces = 4
    scene.cycles.diffuse_bounces = 2
    scene.cycles.transparent_max_bounces = 12
    scene.cycles.seed = 42
    scene.cycles.use_animated_seed = False
    for frame, samples, threshold in ((160, 16, 0.028), (161, 24, 0.025)):
        scene.cycles.samples = samples
        scene.cycles.adaptive_threshold = threshold
        for prop in ("samples", "adaptive_threshold"):
            scene.cycles.keyframe_insert(data_path=prop, frame=frame)

    with group("Dock"):
        dock()
    with group("USB-C"):
        lead(film=True)
    with group("Cabinet"):
        cabinet()
        floor(-79)
    with group("MacBook") as mac:
        laptop()
        rig = link(bpy.data.objects.new("MacBook slide", None))
    for obj in mac.objects:
        if obj != rig:
            obj.parent = rig
    with group("Airflow"):
        airflow(animated=True)

    def pose(frame, sample):
        slide, ray, target, width = shot(sample)
        rig.location.x = -slide * S
        rig.keyframe_insert(data_path="location", index=0, frame=frame)
        cam = camera(ray, target, width)
        cam.keyframe_insert(data_path="location", frame=frame)
        cam.keyframe_insert(data_path="rotation_euler", frame=frame)
        cam.data.keyframe_insert(data_path="ortho_scale", frame=frame)

    # Hold the first pose for nine extra frames and pause after the plug seats.
    for sample in range(136):
        pose(sample + 10, sample)
    pose(160, 135)
    pose(161, 136)
    for frame, label in [
        (1, "Approach"),
        (90, "USB-C close-up"),
        (145, "Seated"),
        (161, "Wide view"),
        (169, "Side intake"),
        (180, "Hinge exhaust"),
    ]:
        scene.timeline_markers.new(label, frame=frame)
    scene.frame_set(1)
    return scene
