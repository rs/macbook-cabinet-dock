#!/usr/bin/env python3
"""Build and render the MacBook cabinet dock Blender project.

Run from any directory with Python 3.10+ and Blender installed:
    python3 source/blender/render.py build
    python3 source/blender/render.py gallery
    python3 source/blender/render.py video
    python3 source/blender/render.py installed --draft
"""

from __future__ import annotations

import argparse
import os
import shutil
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
PROJECT = HERE / "dock.blend"
BUILD_SCRIPT = HERE / "build.py"
DEFAULT_OUTPUT = HERE / "build"
VIDEO_NAME = "MacBook-Dock-Slide-In.mp4"
GALLERY = (
    "assembled",
    "installed",
    "exploded",
    "empty",
    "sliding",
    "side",
    "reverse",
    "gap",
    "retainer",
    "track",
    "saddle",
    "clamp",
    "lower-port",
    "upper-port",
    "seated",
)
EXTRA_SCENES = ("Dock-airflow-4x3", "Dock-airflow-3x4", "social-full", "social-close")
SCENES = (*GALLERY, *EXTRA_SCENES, "animation")


def blender_executable() -> str:
    configured = os.environ.get("BLENDER")
    if configured:
        return configured
    found = shutil.which("blender")
    if found:
        return found
    if sys.platform == "darwin":
        candidate = Path("/Applications/Blender.app/Contents/MacOS/Blender")
        if candidate.exists():
            return str(candidate)
    raise SystemExit("Blender not found. Install Blender or set BLENDER to its executable path.")


def ffmpeg_executable() -> str:
    configured = os.environ.get("FFMPEG")
    found = configured or shutil.which("ffmpeg")
    if not found:
        raise SystemExit("FFmpeg not found. Install FFmpeg or set FFMPEG to its executable path.")
    return found


def run(cmd: list[str]) -> None:
    print("+", subprocess.list2cmdline(cmd), flush=True)
    subprocess.run(cmd, check=True)


def parser() -> argparse.ArgumentParser:
    p = argparse.ArgumentParser(
        description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter
    )
    p.add_argument(
        "--blend", type=Path, default=PROJECT, help=f"Blender project (default: {PROJECT.name})"
    )
    p.add_argument(
        "--output",
        type=Path,
        default=DEFAULT_OUTPUT,
        help="Output directory (default: source/blender/build)",
    )
    p.add_argument(
        "--device",
        default="CPU",
        choices=("CPU", "METAL", "CUDA", "OPTIX", "HIP", "ONEAPI"),
        help="Cycles device",
    )
    p.add_argument(
        "--draft", action="store_true", help="Render at 20%% resolution with reduced samples"
    )
    p.add_argument("--resume", action="store_true", help="Skip stills or frames that already exist")
    p.add_argument("task", choices=("build", "gallery", "covers", "video", *SCENES))
    return p


def blender_command(args: argparse.Namespace) -> list[str]:
    app = blender_executable()
    if args.task == "build":
        if not BUILD_SCRIPT.is_file():
            raise SystemExit(f"Build script is missing: {BUILD_SCRIPT}")
        return [
            app,
            "-b",
            "--factory-startup",
            "--python-exit-code",
            "1",
            "-P",
            str(BUILD_SCRIPT),
            "--",
            str((args.output / "dock.blend").resolve()),
        ]
    if not args.blend.is_file():
        raise SystemExit(f"Blender project is missing: {args.blend}. Run 'build' first.")
    scenes = (
        GALLERY
        if args.task == "gallery"
        else (("Dock-airflow-4x3", "Dock-airflow-3x4") if args.task == "covers" else (args.task,))
    )
    internal = [
        app,
        "-b",
        "--factory-startup",
        str(args.blend.resolve()),
        "--python-exit-code",
        "1",
        "-P",
        str(Path(__file__).resolve()),
        "--",
        "_render",
        "--output",
        str(args.output.resolve()),
        "--device",
        args.device,
    ]
    if args.draft:
        internal.append("--draft")
    if args.resume:
        internal.append("--resume")
    for scene in scenes:
        internal.extend(("--scene", scene))
    return internal


def render_inside_blender(argv: list[str]) -> None:
    import bpy  # Available only inside Blender.

    p = argparse.ArgumentParser()
    p.add_argument("--output", type=Path, required=True)
    p.add_argument("--device", default="CPU")
    p.add_argument("--draft", action="store_true")
    p.add_argument("--resume", action="store_true")
    p.add_argument("--scene", action="append", required=True)
    opts = p.parse_args(argv)
    opts.output.mkdir(parents=True, exist_ok=True)

    addon = bpy.context.preferences.addons.get("cycles")
    prefs = addon.preferences if addon else None
    if prefs is None:
        raise SystemExit(
            "Cycles preferences are unavailable; enable Blender's bundled Cycles add-on."
        )
    try:
        prefs.compute_device_type = "NONE" if opts.device == "CPU" else opts.device
        prefs.refresh_devices()
        devices = list(prefs.devices)
        matching = [device for device in devices if device.type == opts.device]
        if opts.device != "CPU" and not matching:
            available = ", ".join(sorted({d.type for d in devices})) or "none"
            raise SystemExit(
                f"Cycles device {opts.device} is unavailable. Detected device types: {available}. "
                "Use --device CPU or choose an available GPU backend."
            )
        for device in devices:
            device.use = device.type == opts.device
    except (AttributeError, TypeError, RuntimeError) as exc:
        raise SystemExit(f"Cycles device {opts.device} is unavailable: {exc}")

    for name in opts.scene:
        scene = bpy.data.scenes.get(name)
        if scene is None:
            available = ", ".join(sorted(s.name for s in bpy.data.scenes))
            raise SystemExit(f"Scene {name!r} is missing. Available scenes: {available}")
        bpy.context.window.scene = scene
        scene.cycles.device = "CPU" if opts.device == "CPU" else "GPU"
        scene.render.image_settings.file_format = "PNG"
        scene.render.use_file_extension = True
        if opts.draft:
            if name == "animation":
                # The build animates samples per frame. Clear only these scene-level
                # keys for draft renders so the fast sample count is not overridden.
                scene.animation_data_clear()
            scene.render.resolution_percentage = min(scene.render.resolution_percentage, 20)
            scene.cycles.samples = min(scene.cycles.samples, 2)
        if name == "animation":
            frame_dir = opts.output / "frames"
            frame_dir.mkdir(parents=True, exist_ok=True)
            scene.render.image_settings.file_format = "PNG"
            scene.render.filepath = str(frame_dir / "frame-")
            if opts.resume:
                # Blender resumes at a requested frame range. Existing images are preserved.
                scene.render.use_overwrite = False
            bpy.ops.render.render(animation=True, scene=name)
        else:
            destination = opts.output / f"{name}.png"
            if opts.resume and destination.exists():
                print(f"Skipping existing {destination}", flush=True)
                continue
            scene.render.filepath = str(destination)
            bpy.ops.render.render(write_still=True, scene=name)
        print(f"Rendered {name}", flush=True)


def encode_video(output: Path) -> None:
    frames = output / "frames"
    frame_pattern = frames / "frame-%04d.png"
    expected = [frames / f"frame-{frame:04d}.png" for frame in range(1, 241)]
    missing = [path.name for path in expected if not path.is_file()]
    if missing:
        sample = ", ".join(missing[:8])
        suffix = " ..." if len(missing) > 8 else ""
        raise SystemExit(
            f"Video encoding requires all 240 frames (1-240); missing {len(missing)}: {sample}{suffix}."
        )
    target = output / VIDEO_NAME
    cmd = [
        ffmpeg_executable(),
        "-nostdin",
        "-hide_banner",
        "-y",
        "-framerate",
        "24",
        "-start_number",
        "1",
        "-i",
        str(frame_pattern),
        "-frames:v",
        "240",
        "-vf",
        "scale=trunc(iw/2)*2:trunc(ih/2)*2:in_range=full:out_range=tv:out_color_matrix=bt709,format=yuv420p",
        "-c:v",
        "libx264",
        "-crf",
        "16",
        "-preset",
        "medium",
        "-pix_fmt",
        "yuv420p",
        "-color_primaries",
        "bt709",
        "-color_trc",
        "bt709",
        "-colorspace",
        "bt709",
        "-movflags",
        "+faststart",
        "-an",
        "-metadata",
        "title=MacBook cabinet dock | Slide-in USB-C and airflow",
        "-metadata",
        "comment=3D animation of the frontward USB-C profile. Airflow is illustrative.",
        str(target),
    ]
    run(cmd)


def main(argv: list[str] | None = None) -> None:
    argv = list(sys.argv[1:] if argv is None else argv)
    if "--" in argv:
        argv = argv[argv.index("--") + 1 :]
    if argv and argv[0] == "_render":
        render_inside_blender(argv[1:])
        return
    args = parser().parse_args(argv)
    args.output = args.output.expanduser().resolve()
    if args.draft and args.output == DEFAULT_OUTPUT.resolve():
        args.output = args.output / "draft"
    if args.task == "video":
        ffmpeg_executable()  # Check the encoder before spending time rendering the frames.
        args.task = "animation"
        run(blender_command(args))
        encode_video(args.output)
    else:
        run(blender_command(args))


if __name__ == "__main__":
    main()
