# Render the cabinet dock

Open [dock.blend](dock.blend) in Blender to edit the lighting, materials, cameras and animation. The file is self-contained. It opens on the **animation** scene, with the MacBook, cable, dock, cabinet and airflow in separate collections. Press **Space** to play or scrub the timeline. Use the scene selector to switch to a still and **F12** to render it.

The [10-second demo](../../docs/MacBook-Dock-Slide-In.mp4) runs at 24 fps and 1440 × 1080. The camera cuts to the USB-C connection at frame 90. The laptop seats at 145 and the wide view returns at 161. The blue and red ribbons illustrate the direction of airflow. Their motion is stored as shape keys.

## Render from the command line

Use Blender **5.3.1** (the tested version), Python **3.10+** and, for the MP4, FFmpeg with **libx264**. No pip packages or extra Blender add-ons are required. The script looks for `blender` and `ffmpeg` on your PATH and checks the standard macOS Blender app location. Set `BLENDER` or `FFMPEG` to an executable path to override detection.

Run these commands from the repository root. Start with a quick preview of the [installed dock](../../renders/installed.png).

```sh
python3 source/blender/render.py installed --draft
python3 source/blender/render.py gallery
python3 source/blender/render.py video
```

Files go into `source/blender/build/`, with previews under `build/draft/`. The existing gallery and video stay untouched. Drafts use 20% resolution and two samples. The default device is the CPU. Add `--device METAL` for a supported Mac GPU, or see `--help` for other options. Rendering and denoising can vary slightly across devices and Blender releases.

| Task | Output |
| --- | --- |
| `gallery` | All 15 PNGs from the [gallery](../../GALLERY.md) |
| A scene name, e.g. `exploded`, `clamp` or `upper-port` | One PNG with that name |
| `covers` | The 4∶3 and 3∶4 MakerWorld covers |
| `social-full` or `social-close` | A 1280 × 640 social preview |
| `animation` | 240 PNGs in `frames/` |
| `video` | The frames and `MacBook-Dock-Slide-In.mp4` |

For an interrupted run, repeat the same command with `--resume` to skip existing files. Use a fresh `--output DIR` after changing the scene or render settings. The first-layer map in the main README comes from slicer toolpaths and is separate from the Blender gallery.

## Rebuild from source

The scripts can also create the entire project from the repository's [print meshes](../../stl/). The build writes a new file under `build/`. Pass that file explicitly to render your changes.

```sh
python3 source/blender/render.py build
python3 source/blender/render.py installed --blend source/blender/build/dock.blend --draft
python3 source/blender/render.py video --blend source/blender/build/dock.blend
```

- [build.py](build.py) composes the gallery, covers and social previews.
- [placement.py](placement.py) returns each printed part to its position in the assembly. It assumes the orientations and origins of the published STL pairs.
- [studio.py](studio.py) builds the materials, lights, cabinet, laptop and cable. The meshes in [props/](props/) represent the plug, strain relief and cable ties for rendering only.
- [animation.py](animation.py) sets the camera cuts, slide motion, holds and sampling.
- [airflow.py](airflow.py) defines the paths, colors and shape keys for the arrows.
- [render.py](render.py) runs Blender in the background and encodes the MP4.

If you edit the Blender file directly, save a copy and use `--blend path/to/copy.blend`. Running `build` recreates the scenes from Python and replaces the previous build in the selected output directory.
