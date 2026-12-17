# MacBook cabinet dock

**Designed for the Bambu Lab H3C** · 16-inch MacBook Pro · White PETG HF and black TPU 75A

Slide the closed MacBook into the dock from the front and **the USB-C cable plugs in automatically**. The dock screws to the left side of a drawer cabinet, with the hinge up and the MagSafe side toward the back.

[**Watch the demo**](#slide-in-demo) · [Rotate in 3D](https://rs.github.io/macbook-cabinet-dock/) · [Print files](#choose-one-complete-project) · [Assembly guide (PDF)](docs/MacBook-Cabinet-Dock-Assembly.pdf) · [Gallery](GALLERY.md) · [OpenSCAD](source/dock.scad) · [STLs](stl/)

![Cabinet-mounted MacBook Pro with blue arrows pointing into both sides and red arrows rising from the hinge](renders/installed.png)

*The blue arrows show cool air entering the unobstructed side intakes. With the hinge at the top, warm air exits upward (red).*

## Choose one complete project

Pick the **free USB-C port** on the MagSafe side. A Nano YubiKey can stay in the other port. Both projects include all four parts on one plate, with the TPU pads, material assignments and support settings saved.

| Free USB-C port with hinge up | Bambu Studio project | Slicer estimate |
| --- | --- | --- |
| Lower · farther from hinge | [Frontward.3mf](https://github.com/rs/macbook-cabinet-dock/raw/refs/heads/main/bambu/Complete-dock-frontward.3mf) | 185.8 g · 8 h 56 min |
| Upper · closer to hinge | [Hingeward.3mf](https://github.com/rs/macbook-cabinet-dock/raw/refs/heads/main/bambu/Complete-dock-hingeward.3mf) | 196.3 g · 9 h 33 min |

[Compare the two port positions](GALLERY.md#usb-c-alignment) · [Check the cable](#cable-and-hardware) · [Assembly](#assembly)

## Slide-in demo

The animation shows the Frontward dock. Watch the hinge slide under the padded retainer as the USB-C plug lines up with the lower port. The Nano YubiKey stays in the upper port.

https://github.com/user-attachments/assets/fe59f428-df69-4e08-96e5-ddfcd0f2ef06

[Open the video file (MP4, 10 seconds)](docs/MacBook-Dock-Slide-In.mp4) · [Editable Blender project](source/blender/dock.blend) · [Regenerate the renders and video](source/blender/)

## Print on the H3C

Open the chosen 3MF **as a project** in Bambu Studio. Keep the saved layout so the support feet under the cable pocket stay clear of the back-left corner. Check the filament mapping, slice the plate and inspect the first layer before printing.

| Setting | Saved value |
| --- | --- |
| Build plate | Engineering Plate |
| Filament 1 · body, supports and interfaces | White PETG HF · 1.75 mm · 0.4 mm Standard |
| Filament 2 · pads and liner | Black TPU 75A · 2.85 mm · 0.4 mm FlexFeed |
| Process | 0.20 mm layers · 4 walls · 15% gyroid |
| Supports | Automatic tree · 30° threshold · On build plate only **off** |

The cable-end support feet start **27.7 mm** from the left edge and **28.5 mm** from the rear edge for Frontward, or **25.7 mm** and **26.6 mm** for Hingeward. Check that the entire footprint sticks on layer one.

<details>
<summary>First-layer map and support settings</summary>

![First-layer paths for both complete docks with the cable-end supports in teal](renders/complete-first-layer.png)

Both projects use 2.3 mm tree branches, 6 mm first-layer support expansion, two top and two bottom interface layers, 0.20 mm top and bottom Z gaps, and 0.35 mm XY clearance. First-layer speed is 35 mm/s with 55 mm/s infill. In the checked slices the support interfaces stayed clear of the TPU pads.

</details>

## Cable and hardware

The clamp fits the modeled housing of the **[iVANKY Thunderbolt 5 USB-C cable](https://ivanky.com/products/thunderbolt-5-cable)**, 2 m, 240 W, [Amazon.fr ASIN B0HFZJ54ZF](https://www.amazon.fr/dp/B0HFZJ54ZF). The housing dimensions estimated from ruler photos are 27.6 × 12.6 × 7.0 mm, with 6.7 mm of exposed metal tip. Check your plug and strain relief before printing.

- Four screws sized for the cabinet panel thickness and drawer clearance
- Two nylon ties, 2.5 mm wide and at least 140 mm long
- 0.20 mm UHMW tape, including a 12 mm wide strip about 254 mm long for the track

## Assembly

[**Illustrated assembly guide (PDF, 2 pages)**](docs/MacBook-Cabinet-Dock-Assembly.pdf) · Covers the track and retainer, cabinet mounting, cable clamp and first fit.

Two padded seats carry the weight. The diagonal guides limit tilt, and a ramp guides the hinge under the top retainer before the plug reaches the port. The 24 mm gap behind the laptop leaves room for your fingers when pulling it out.

| Assembled dock | Four printed parts |
| --- | --- |
| [![White PETG dock with black TPU contact pads](renders/assembled.png)](renders/assembled.png) | [![Frame, track, top retainer and USB-C clamp separated at their joints](renders/exploded.png)](renders/exploded.png) |

1. Remove the supports and clear the two sockets and cable-tie tunnels. Slide the track tongue into the front seat and seat the top retainer flush in the frame.
2. Level the assembled dock against the left cabinet panel, with the cable pocket at the back. Mark all four holes and fasten the dock.
3. Center the long UHMW strip over both floor pads and the rail. Trim it flush. Add tape to the small side pads. Leave the hinge pad and USB-C pocket bare.
4. With the cable out, support the laptop by hand and slide it along the track. Check that both seats carry the load and the hinge passes under the retainer without covering a vent.
5. Remove the MacBook. Seat the plug in its liner with the tip toward the laptop. Place the padded clamp over the housing with its shoulder at the ribbed boot. Run the ties through the tunnels and over the clamp grooves. Tighten them alternately with the heads facing outward.
6. Slide the laptop in slowly. Stop if the plug catches. Compare seating with a hand-plugged connection, check clearance around the Nano key, then withdraw straight. Confirm the plug stays seated before trimming the ties.

| Cable clamp | Fully seated |
| --- | --- |
| [![Two ties securing the plug housing](renders/clamp.png)](renders/clamp.png) | [![Cable, Nano key and hinge retainer with the Mac in place](renders/seated.png)](renders/seated.png) |

The [interactive viewer](https://rs.github.io/macbook-cabinet-dock/) shows the lower-port version. Drag to rotate, pinch or scroll to zoom, and use **Slide out** or **Exploded** to inspect the fit. The laptop and cabinet are reference models. Verify physical fit, USB-C engagement and support under load before leaving the laptop unattended.

## Source and individual parts

The [OpenSCAD model](source/dock.scad) uses millimetres. Set `usb_port` to `frontward` or `hingeward` and keep `dock_end = "left"` for this installation. Select `assembled`, `installed` or `exploded` in `part` to inspect the dock. For component exports, select `main`, `cap`, `base` or `keeper` with the suffix `_petg` or `_tpu`. Source exports use assembly coordinates.

The [frontward STLs](stl/frontward/) and [hingeward STLs](stl/hingeward/) use the print orientations. Each set has four pairs, numbered **01** frame, **02** cable clamp, **03** track and **04** top retainer. Load each PETG/TPU pair together as **one object with multiple parts** to keep its alignment. Use the same variant for all four. The complete 3MF already includes these parts.
