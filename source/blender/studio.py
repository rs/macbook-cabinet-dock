"""Build the studio and models. Model coordinates are in millimetres."""

from contextlib import contextmanager
from math import cos, pi, radians, sin
from pathlib import Path

import bpy
from mathutils import Matrix, Vector
from placement import part_source

PROPS = Path(__file__).resolve().parent / "props"
S = 0.01  # Blender units per millimetre in this studio
_meshes = {}


def v(point):
    return Vector(point) * S


def link(obj):
    bpy.context.scene.collection.objects.link(obj)
    return obj


@contextmanager
def group(name):
    """Organize the outliner, including objects added by Blender operators."""
    sc = bpy.context.scene
    previous = set(sc.objects)
    collection = bpy.data.collections.new(f"{sc.name} / {name}")
    sc.collection.children.link(collection)
    yield collection
    for obj in [o for o in sc.objects if o not in previous]:
        collection.objects.link(obj)
        sc.collection.objects.unlink(obj)


def aim(obj, point):
    obj.rotation_euler = (v(point) - obj.location).to_track_quat("-Z", "Y").to_euler()


def mat(name, c, r=0.45, m=0):
    q = bpy.data.materials.new(name)
    if bpy.app.version < (5, 0, 0):
        q.use_nodes = True
    q.diffuse_color = (*c, 1)
    surf = q.node_tree.nodes["Principled BSDF"]
    for key, v in [("Base Color", (*c, 1)), ("Roughness", r), ("Metallic", m)]:
        surf.inputs[key].default_value = v
    return q


def oak(name, scale):
    q = mat(name, (0.52, 0.34, 0.2), 0.54)
    n = q.node_tree.nodes
    con = q.node_tree.links.new
    xyz = n.new("ShaderNodeTexCoord")
    mul = n.new("ShaderNodeVectorMath")
    mul.operation = "MULTIPLY"
    mul.inputs[1].default_value = scale
    con(xyz.outputs["Object"], mul.inputs[0])
    grain = n.new("ShaderNodeTexNoise")
    con(mul.outputs[0], grain.inputs["Vector"])
    for k, v in [("Scale", 3.9), ("Detail", 5), ("Roughness", 0.57), ("Distortion", 0.29)]:
        grain.inputs[k].default_value = v
    wood = n.new("ShaderNodeValToRGB")
    for node, x in [(xyz, -1280), (mul, -1070), (grain, -860), (wood, -600)]:
        node.location = (x, 300)
    wood.color_ramp.elements[0].position = 0.24
    wood.color_ramp.elements[0].color = (0.31, 0.163, 0.072, 1)
    wood.color_ramp.elements[1].position = 0.78
    wood.color_ramp.elements[1].color = (0.63, 0.43, 0.26, 1)
    con(grain.outputs["Fac"], wood.inputs[0])
    con(wood.outputs[0], n["Principled BSDF"].inputs["Base Color"])
    return q


white = mat("Chalk white PETG", (0.85, 0.855, 0.85), 0.41)
black = mat("Black TPU", (0.006, 0.007, 0.009), 0.61)
jacket = mat("Braid", (0.015, 0.016, 0.019), 0.69)
nylon = mat("Black nylon", (0.018, 0.02, 0.023), 0.40)
alum = mat("Space black aluminum", (0.139, 0.155, 0.178), 0.34, 0.67)

rim = mat("Screen gasket", (0.006, 0.008, 0.009), 0.44)
brushed = mat("Nickel", (0.56, 0.57, 0.58), 0.26, 0.85)
steel = mat("Graphite steel", (0.035, 0.04, 0.045), 0.31, 0.67)
warm = mat("Backdrop", (0.22, 0.25, 0.283), 0.73)
deep = mat("Cabinet interior", (0.036, 0.029, 0.025), 0.6)
slat = oak("Oak side grain", (10, 13, 0.57))
drawer = oak("Oak drawer", (12, 0.48, 14))
top = oak("Oak top", (0.44, 11, 13))


def light(name, p, target, power, size, col):
    d = bpy.data.lights.new(name, "AREA")
    d.energy = power
    d.size = size * S
    d.shape = "DISK"
    d.color = col
    ob = link(bpy.data.objects.new(name, d))
    ob.location = v(p)
    aim(ob, target)


def begin(name):
    # The factory scene is empty when the build starts.
    scene = bpy.context.scene
    if len(scene.objects):
        scene = bpy.data.scenes.new(name)
        bpy.context.window.scene = scene
    scene.name = name
    scene.unit_settings.system = "METRIC"
    scene.unit_settings.scale_length = 0.001 / S
    scene.unit_settings.length_unit = "MILLIMETERS"
    scene.render.engine = "CYCLES"
    scene.cycles.samples = 24
    scene.cycles.max_bounces = 5
    scene.cycles.diffuse_bounces = 3
    scene.cycles.use_denoising = True
    scene.cycles.adaptive_threshold = 0.025
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGB"
    scene.render.image_settings.compression = 35
    scene.render.resolution_percentage = 100
    scene.render.use_stamp = False
    scene.render.filepath = "//build/" + name + "/"
    scene.world = bpy.data.worlds.get("Studio") or bpy.data.worlds.new("Studio")
    if bpy.app.version < (5, 0, 0):
        scene.world.use_nodes = True
    w = scene.world.node_tree.nodes["Background"]
    w.inputs[0].default_value = (0.78, 0.85, 0.94, 1)
    w.inputs[1].default_value = 0.37
    scene.view_settings.view_transform = "AgX"
    scene.view_settings.look = "AgX - Medium High Contrast"
    scene.view_settings.exposure = -0.28
    with group("Studio"):
        light("Sky", (-300, 290, 680), (-140, 0, 110), 550, 340, (1, 0.94, 0.88))
        light("Return", (280, 245, 345), (-60, 15, 155), 268, 310, (0.86, 0.93, 1))
        light("Edge", (-15, -330, 460), (-160, 0, 130), 600, 320, (1, 0.965, 0.92))
        light("Strip", (-590, -60, 320), (-290, -50, 90), 330, 280, (0.96, 0.98, 1))
        camdata = bpy.data.cameras.new(name)
        camdata.type = "ORTHO"
        cam = link(bpy.data.objects.new("Camera / " + name, camdata))
        scene.camera = cam

    return scene


def finish(o, q, r=0, smooth=False):
    o.data.materials.append(q)
    if smooth:
        for f in o.data.polygons:
            f.use_smooth = True
        m = o.modifiers.new("Edge break", "EDGE_SPLIT")
        m.split_angle = radians(29)
        m.use_edge_sharp = False
    if r > 0:
        m = o.modifiers.new("Fillets", "BEVEL")
        m.width = r * S
        m.segments = 5
        m.limit_method = "ANGLE"
        m.angle_limit = 0.5
        o.modifiers.new("Face normals", "WEIGHTED_NORMAL")
    return o


def box(name, lo, hi, q, r=0):
    a = v(lo)
    c = v(hi)
    bpy.ops.mesh.primitive_cube_add(size=1, location=(a + c) / 2)
    ob = bpy.context.object
    ob.name = name
    ob.dimensions = c - a
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return finish(ob, q, r)


def mesh(path, material, shift=(0, 0, 0), pose=None):
    """Reuse the same mesh data across shots. Mirror the dock for the left panel."""
    if path not in _meshes:
        bpy.ops.wm.stl_import(filepath=str(path))
        obj = bpy.context.object
        transform = Matrix.Diagonal((-S, S, S, 1))
        if pose is not None:
            transform = transform @ Matrix(pose)
        obj.data.transform(transform)
        # The print meshes are already mirrored for a left-hand installation.
        # The cable and ties are still in the original CAD coordinates.
        if transform.to_3x3().determinant() < 0:
            obj.data.flip_normals()
        obj.data.update()
        obj.name = obj.data.name = path.stem
        finish(obj, material, smooth=True)
        _meshes[path] = obj
    else:
        obj = link(_meshes[path].copy())
    obj.location = v(shift)
    return obj


def dock(explode=False, uncap=0, port="frontward"):
    offsets = {"main": (0, 0, 0), "cap": (0, 0, 34), "base": (53, 0, 0), "keeper": (0, 0, 44)}
    parts = []
    for part in ("main", "cap", "keeper", "base"):
        shift = offsets[part] if explode else (0, 0, uncap if part == "cap" else 0)
        for material, shader in (("petg", white), ("tpu", black)):
            path, pose = part_source(port, part, material)
            parts.append(mesh(path, shader, shift, pose))
    return parts


def curve(points, diam, q):
    data = bpy.data.curves.new("Sleeved cable", "CURVE")
    data.dimensions = "3D"
    data.resolution_u = 28
    data.bevel_depth = diam * S / 2
    data.bevel_resolution = 5
    sp = data.splines.new("BEZIER")
    sp.bezier_points.add(len(points) - 1)
    for p, xyz in zip(sp.bezier_points, points):
        p.co = v(xyz)
        p.handle_left_type = "AUTO"
        p.handle_right_type = "AUTO"
    o = link(bpy.data.objects.new(data.name, data))
    o.data.materials.append(q)


def lead(port="frontward", tied=True, film=False):
    offset = 0 if port == "frontward" else 14.5
    h = 180 + offset
    for name, m in [("tip", brushed), ("head", nylon), ("boot", jacket)]:
        mesh(PROPS / f"cable-{name}.stl", m, (0, 0, offset))
    if tied:
        mesh(PROPS / f"{port}-straps.stl", nylon)
        for x in [11.7, 20.7]:
            box("Tie lock", (x - 2.1, 37.4, h + 10), (x + 2.1, 42, h + 13.05), nylon, 0.46)
    tail = (
        [(111, -62, h - 239), (54, -105, -76), (31, -161, -76)] if film else [(120, -60, h - 235)]
    )
    curve(
        [
            (55.8, 32.3, h),
            (65, 32.3, h),
            (76, 32.1, h - 1.2),
            (88, 28, h - 7),
            (100, 17, h - 23),
            (109, 1, h - 48),
            (114, -24, h - 90),
            (115, -41, h - 181),
            *tail,
        ],
        4.8,
        jacket,
    )


def screw(x, z):
    bpy.ops.mesh.primitive_cylinder_add(
        vertices=48, radius=0.042, depth=0.023, location=v((x, 6.5, z)), rotation=(pi / 2, 0, 0)
    )
    bpy.context.object.name = "Mounting screw"
    finish(bpy.context.object, steel, 0.4)
    for ang in [0, pi / 2]:
        o = box("Drive slot", (x - 2.35, 7.65, z - 0.48), (x + 2.35, 7.88, z + 0.48), black, 0.10)
        o.rotation_euler.y = ang + 0.28


def cabinet():
    parts = [
        box("Left side", (-394, -18, -79), (82, -0.04, 297), slat, 1.8),
        box("Body", (-392, -344, -76), (82, -17, 296), deep, 2),
        box("Top", (-419, -355, 297), (87, 6, 317), top, 2.6),
    ]
    for lo, hi in [(-77, 53), (56, 177), (180, 294)]:
        parts.append(box("Drawer", (-413, -343, lo), (-395, -3, hi), drawer, 1.65))
        parts.append(box("Pull", (-432, -234, hi - 32), (-424, -112, hi - 26), steel, 1.9))
        for y in [-224, -122]:
            box("Pull stand", (-425, y - 2.5, hi - 31.8), (-412, y + 2.5, hi - 26.2), steel, 0.95)
    for x, z in [(-44, 24), (-253, 24), (27, 147), (-40, 210)]:
        screw(x, z)
    return parts


def laptop(slide=0, port="frontward"):
    # Rounded side profile with a separate lid, gasket and top hinge.
    def body(name, sets, q):
        pts = []
        fs = []
        for y, inset in sets:
            r = 9 - inset
            for cx, cz, angle in [
                (-9, 9, -90),
                (-9, 239.1, 0),
                (-346.7, 239.1, 90),
                (-346.7, 9, 180),
            ]:
                for j in range(13):
                    angle1 = radians(angle + 90 * j / 12)
                    pts.append(v([cx + r * cos(angle1) - slide, y, cz + r * sin(angle1)]))
        n = 52
        fs.append(tuple(range(n)))
        for k in range(len(sets) - 1):
            for j in range(n):
                a = k * n + j
                t = k * n + (j + 1) % n
                fs.append((a, a + n, t + n, t))
        fs.append(tuple(reversed(range(len(pts) - n, len(pts)))))
        m = bpy.data.meshes.new(name)
        m.from_pydata(pts, [], fs)
        m.update()
        return finish(link(bpy.data.objects.new(name, m)), q, smooth=True)

    body(
        "MacBook Pro",
        [
            (24, 3.25),
            (24.1, 2.3),
            (24.45, 1.42),
            (25, 0.75),
            (25.8, 0.29),
            (26.6, 0.06),
            (27.1, 0),
            (36.28, 0),
            (36.56, 0.17),
            (36.72, 0.36),
        ],
        alum,
    )
    body("Gasket", [(36.70, 0.55), (37.15, 0.55)], rim)
    body(
        "Lid",
        [
            (37.1, 0.28),
            (37.31, 0.01),
            (38.75, 0.01),
            (39.5, 0.2),
            (40, 0.58),
            (40.55, 1.33),
            (40.8, 2.32),
        ],
        alum,
    )

    def case(name, lo, hi, q, r):
        delta = Vector((-slide, 0, 0))
        return box(name, Vector(lo) + delta, Vector(hi) + delta, q, r)

    case("Hinge", (-320.7, 28.5, 247.92), (-35, 36.92, 248.15), rim, 0.1)
    case("Hinge cover", (-316, 31.3, 247.99), (-39.7, 36.7, 248.22), steel, 0.1)
    for z in (180, 194.5):
        case("Port", (-0.3, 30.55, z - 4.55), (0.04, 34.05, z + 4.55), rim, 0.14)
    z = 194.5 if port == "frontward" else 180
    case("Nano key", (-0.04, 28.8, z - 5.05), (5.5, 35.8, z + 5.05), nylon, 1.25)
    case("Touch", (5.48, 30.7, z - 2.6), (5.56, 33.9, z + 2.6), steel, 0.03)
    case("Power inlet", (-0.15, 29.8, 209), (0.08, 34.1, 227), rim, 0.1)
    for i in range(5):
        case("Pin", (0.076, 31.6, 213 + i * 2.4), (0.13, 32.25, 213.7 + i * 2.4), brushed, 0.02)


def floor(h):
    bpy.ops.mesh.primitive_plane_add(size=100, location=(0, 0, (h - 0.025) * S))
    bpy.context.object.name = "Studio floor"
    bpy.context.object.data.materials.append(warm)


def camera(ray, target, width):
    """Set a fixed-width orthographic view or a starting pose for framing."""
    cam = bpy.context.scene.camera
    cam.location = v(target) + Vector(ray).normalized() * 13
    aim(cam, target)
    if width:
        cam.data.ortho_scale = width * S
    return cam


def view(ray, target=(-125, 25, 120), width=0, objects=None, aspect=1.5, pad=1.14):
    sc = bpy.context.scene
    sc.render.resolution_x = 1800
    sc.render.resolution_y = round(1800 / aspect)
    cam = camera(ray, target, width)
    if objects:
        bpy.context.view_layer.update()
        inv = cam.matrix_world.inverted()
        pts = [inv @ (o.matrix_world @ p.co) for o in objects for p in o.data.vertices]
        x = [p.x for p in pts]
        y = [p.y for p in pts]
        off = Vector(((min(x) + max(x)) * 0.5, (min(y) + max(y)) * 0.5, 0))
        cam.location += cam.rotation_euler.to_quaternion() @ off
        cam.data.ortho_scale = pad * max(max(x) - min(x), (max(y) - min(y)) * aspect)
        return max(y) - min(y)


def ease(t):
    t = min(1, max(0, t))
    return t * t * (3 - 2 * t)
