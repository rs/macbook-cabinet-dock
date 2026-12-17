"""Illustrative 3D airflow ribbons for the installed dock and the last shot."""

import bpy
from mathutils import Vector
from studio import ease, link, v

RAY = Vector((-0.73, 1, 0.45)).normalized()


def fluid(hot):
    material = bpy.data.materials.new("Hinge exhaust" if hot else "Side intake")
    material.diffuse_color = (1, 0.06, 0.02, 1) if hot else (0.01, 0.37, 1, 1)
    if bpy.app.version < (5, 0, 0):
        material.use_nodes = True
    nodes = material.node_tree.nodes
    connect = material.node_tree.links.new
    nodes.remove(nodes["Principled BSDF"])
    air = nodes.new("ShaderNodeBsdfTransparent")
    ink = nodes.new("ShaderNodeEmission")
    mix = nodes.new("ShaderNodeMixShader")
    pos = nodes.new("ShaderNodeAttribute")
    pos.attribute_name = "intensity"
    col = nodes.new("ShaderNodeAttribute")
    col.attribute_name = "spectrum"
    for node, x, y in [
        (pos, -580, 350),
        (col, -580, -130),
        (air, -290, 100),
        (ink, -290, -130),
        (mix, -30, 180),
    ]:
        node.location = (x, y)
    connect(pos.outputs["Fac"], mix.inputs[0])
    connect(col.outputs["Color"], ink.inputs[0])
    connect(air.outputs[0], mix.inputs[1])
    connect(ink.outputs[0], mix.inputs[2])
    connect(mix.outputs[0], nodes["Material Output"].inputs[0])
    return material


cool = fluid(False)
heat = fluid(True)


def animate(obj, points, hot):
    """Store the partial ribbons in the file. No drivers or frame callbacks needed."""
    start, steps = (178, 21) if hot else (167, 20)
    obj.shape_key_add(name="Full length")
    # The first eased step is less than 1% of the trajectory.
    for frame, hidden in ((start + 1, True), (start + 2, False)):
        obj.hide_render = obj.hide_viewport = hidden
        for prop in ("hide_render", "hide_viewport"):
            obj.keyframe_insert(data_path=prop, frame=frame)
    for step in range(2, steps):
        frame = start + step
        key = obj.shape_key_add(name=f"Frame {frame}", from_mix=False)
        for vertex, co in zip(key.data, points(ease(step / steps))):
            vertex.co = co
        for delta, weight in ((-1, 0), (0, 1), (1, 0)):
            key.value = weight
            key.keyframe_insert(data_path="value", frame=frame + delta)


def stream(name, path, hot, radius, animated):
    """Two connected cubic Béziers, with the arrow silhouette facing the camera."""
    controls = list(map(Vector, path))

    def point(t):
        if t <= 0.50:
            p, q, u, w = controls[:4]
            t = t * 2
        else:
            p, q, u, w = controls[3:]
            t = 2 * t - 1
        return p * (1 - t) ** 3 + 3 * q * t * (1 - t) ** 2 + 3 * u * t * t * (1 - t) + w * t**3

    columns = [-1, -0.94, -0.79, -0.48, 0, 0.48, 0.79, 0.94, 1]
    rows = []
    for j in range(81):
        t = j / 80 * 0.84
        rows.append((t, radius * (1.0 + 0.65 * (1 - t) ** 1.5)))
    rows.append((0.841, radius * 2.48))
    for j in range(1, 24):
        rows.append((0.841 + 0.159 * j / 23, radius * 2.48 * (1 - j / 23) + 0.03))

    def points(progress):
        for t, width in rows:
            t *= progress
            width *= min(1, progress * 2.6)
            center = point(t)
            tangent = point(t + 0.0001) - point(t - 0.0001)
            normal = RAY.cross(tangent).normalized()
            for u in columns:
                yield v(center + normal * width * u)

    n = len(columns)
    faces = []
    for row in range(len(rows) - 1):
        for col in range(n - 1):
            i = row * n + col
            faces.append((i, i + 1, i + n + 1, i + n))
    geom = bpy.data.meshes.new(name)
    geom.from_pydata(list(points(1)), [], faces)
    geom.update()
    geom.attributes.new("intensity", "FLOAT", "POINT")
    geom.color_attributes.new(name="spectrum", type="FLOAT_COLOR", domain="POINT")
    intensity = geom.attributes["intensity"].data
    spectrum = geom.color_attributes["spectrum"].data
    shade = Vector((1.4, 0.016, 0.001) if hot else (0.001, 0.18, 1.24))
    tail = Vector((2.0, 0.39, 0.006) if hot else (0.008, 1.25, 2.3))
    for row, (t, _) in enumerate(rows):
        opacity = min(1, t / 0.79) ** 0.86
        for col, u in enumerate(columns):
            i = row * n + col
            k = abs(u)
            intensity[i].value = min(
                1, (0.17 + 0.83 * opacity if hot else 0.97 * opacity) * (0.77 + 0.23 * k)
            )
            color = shade.lerp(tail, max(0, 1 - t * 1.3) * 0.65 + 0.20 * (1 - k))
            spectrum[i].color = (*color, 1)
    obj = link(bpy.data.objects.new(name, geom))
    geom.materials.append(heat if hot else cool)
    obj.visible_glossy = obj.visible_diffuse = obj.visible_shadow = obj.visible_transmission = False
    if animated:
        animate(obj, points, hot)


def airflow(animated=False):
    # The visible lid is at Y=40.8. The intake is at the bottom cover near Y=25.
    for side in (0, 1):
        for i in (-1, 0, 1):
            z = 101 + 21 * i
            x0 = 0 if side == 0 else -355.7
            sign = 1 if side == 0 else -1

            def along(x, y, z, origin=x0, direction=sign):
                return (origin + direction * x, y, z)

            if side == 0:
                path = [
                    along(132, 87, z - 33 + 6 * i),
                    along(115, 82, z - 4 + 5 * i),
                    along(103, 66, z + 3 + 4 * i),
                    along(79, 54, z + 4 + 3 * i),
                    along(55, 42, z + 5 + 2 * i),
                    along(37, 28, z + 1),
                    along(16, 26, z),
                ]
            else:
                path = [
                    along(147, 33, z - 18 + 6 * i),
                    along(122, 34, z - 11 + 5 * i),
                    along(109, 36, z + 8 + 4 * i),
                    along(85, 34, z + 9 + 3 * i),
                    along(62, 32, z + 10 + 2 * i),
                    along(43, 27, z),
                    along(7.5, 26, z),
                ]
            stream("Cool air", path, False, 3.44, animated)
    for x0 in (-77, -278.7):
        for i in (-1, 0, 1):
            x = x0 + i * 22.8
            dz = 4 if i == 0 else 0
            path = [
                (x, 30, 249),
                (x, 30, 268),
                (x + 1, 33, 277),
                (x + 3, 41, 293),
                (x + 5, 49, 309),
                (x + 1, 54, 333),
                (x - 2, 54, 361 + dz),
            ]
            stream("Warm air", path, True, 3.28, animated)
