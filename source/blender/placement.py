"""Map the published, plate-oriented STL meshes into dock assembly space.

The returned 4x4 matrices act on column vectors ``(x, y, z, 1)`` in mm.
They undo the part print orientation, its plate placement, and the shared
per-object origin used when the STL exports were split by material. The result
is in the original CAD coordinates before mirroring for the left panel.
"""

from pathlib import Path

_PART_FILES = {
    "main": "01-frame",
    "cap": "02-clamp",
    "base": "03-track",
    "keeper": "04-retainer",
}
_MATERIALS = {"petg": "PETG", "tpu": "TPU"}

# Inverse print poses, indexed by (port, part). Values are affine transforms
# from each published STL's mm coordinates back to the original assembly.
_POSES = {
    ("frontward", "main"): (
        (0.6230508881993243, -0.5710890449200805, 0.53447629, 94.8215195644409),
        (-0.6756983119910294, -0.7371782699239392, 0.0, 234.71326729620682),
        (-0.3940042983889009, 0.3611447188582239, 0.84518347, 60.50021751387237),
        (0.0, 0.0, 0.0, 1.0),
    ),
    ("hingeward", "main"): (
        (0.6182447358210362, -0.5762886022773904, 0.53447629, 94.02379495679901),
        (-0.6818502985617141, -0.7314917503205755, 0.0, 238.7065314164675),
        (-0.39096498855638445, 0.3644328097466615, 0.84518347, 61.00468180675288),
        (0.0, 0.0, 0.0, 1.0),
    ),
    ("frontward", "cap"): (
        (-1.0, 0.0, 0.0, -9.127259254455566),
        (0.0, -1.0, 0.0, 42.6727409362793),
        (0.0, 0.0, -1.0, 190.1199951171875),
        (0.0, 0.0, 0.0, 1.0),
    ),
    ("hingeward", "cap"): (
        (-1.0, 0.0, 0.0, -9.127259254455566),
        (0.0, -1.0, 0.0, 42.6727409362793),
        (0.0, 0.0, -1.0, 204.6199951171875),
        (0.0, 0.0, 0.0, 1.0),
    ),
    ("frontward", "base"): (
        (0.7660444431, -0.6427876097, 0.0, 121.23278686168061),
        (-0.6427876097, -0.7660444431, 0.0, 162.1305086809032),
        (0.0, 0.0, 1.0, -16.0),
        (0.0, 0.0, 0.0, 1.0),
    ),
    ("hingeward", "base"): (
        (0.7660444431, -0.6427876097, 0.0, 121.23278686168061),
        (-0.6427876097, -0.7660444431, 0.0, 162.1305086809032),
        (0.0, 0.0, 1.0, -16.0),
        (0.0, 0.0, 0.0, 1.0),
    ),
    ("frontward", "keeper"): (
        (-1.0, 0.0, 0.0, 51.86170196533203),
        (0.0, 0.0, 1.0, 0.0),
        (0.0, -1.0, 0.0, 257.0198974609375),
        (0.0, 0.0, 0.0, 1.0),
    ),
    ("hingeward", "keeper"): (
        (-1.0, 0.0, 0.0, 51.86170196533203),
        (0.0, 0.0, 1.0, 0.0),
        (0.0, -1.0, 0.0, 257.0198974609375),
        (0.0, 0.0, 0.0, 1.0),
    ),
}


def part_source(port: str, part: str, material: str) -> tuple[Path, tuple[tuple[float, ...], ...]]:
    """Return a published STL path and its inverse print-pose matrix.

    Args:
        port: ``"frontward"`` or ``"hingeward"``.
        part: ``"main"``, ``"cap"``, ``"base"``, or ``"keeper"``.
        material: ``"petg"`` or ``"tpu"`` (case-insensitive).
    """
    port = str(port).lower()
    part = str(part).lower()
    material = str(material).lower()
    if port not in ("frontward", "hingeward"):
        raise ValueError("port must be 'frontward' or 'hingeward'")
    if part not in _PART_FILES:
        raise ValueError("part must be 'main', 'cap', 'base', or 'keeper'")
    if material not in _MATERIALS:
        raise ValueError("material must be 'petg' or 'tpu'")

    repo_root = Path(__file__).resolve().parents[2]
    path = repo_root / "stl" / port / f"{port}-{_PART_FILES[part]}-{_MATERIALS[material]}.stl"
    return path, _POSES[(port, part)]
