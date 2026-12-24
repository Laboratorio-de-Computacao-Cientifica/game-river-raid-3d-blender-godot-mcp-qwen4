# River Raiders 3D - Procedural stylized-realistic asset builder.
# Run headless:  blender --background --factory-startup --python tools/build_assets.py
# Conventions: Blender Z-up, 1 unit = 1 m. glTF export maps Blender +Y to Godot -Z.
#   Player faces +Y (Godot forward). Enemies and bosses face -Y (toward the player).
#   Terrain: X = across the river, Y = along the river, Z = height.
# Colors live in the vertex color layer "Col"; material names are matched by
# scripts/level/art_kit.gd to attach Godot shaders (terrain, foliage, waterfall).
import math
import os
import random

import bpy
import bmesh
from mathutils import Matrix, Vector, noise

HERE = os.path.dirname(os.path.abspath(__file__))
OUT_DIR = os.path.abspath(os.path.join(HERE, "..", "assets", "3d", "exported"))

CHUNK_LEN = 80.0
SHORE_Y = 1.0  # flat shore height, mirrored by RiverChunk.SHORE_Y
MAT_CACHE = {}


def lin(hexcode):
    """sRGB hex -> linear RGB (Blender and glTF vertex colors are linear)."""
    def f(c):
        return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
    h = hexcode.lstrip("#")
    return tuple(f(int(h[i:i + 2], 16) / 255.0) for i in (0, 2, 4))


C = {k: lin(v) for k, v in {
    "orange": "#f2721c", "orange_d": "#b9480f", "white": "#e9edf0", "graphite": "#2c3038",
    "steel": "#8b939c", "steel_d": "#5b626c", "canopy": "#0f3f55", "black": "#15171b",
    "red": "#a9211f", "red_d": "#6d1414", "olive": "#5d6b3c", "olive_d": "#3d4729",
    "grey": "#5d636b", "bark": "#5a3b24", "bark_l": "#7a5533",
    "leaf_a": "#2f8a3a", "leaf_b": "#4fa832", "leaf_dark": "#1f5f35", "leaf_lime": "#86bd3c",
    "palm": "#3d9a3a", "palm_l": "#7cbc3f", "pine": "#1f5646", "snow": "#eef4fb",
    "shrub": "#8a8f3c", "cactus": "#3f7d3f", "flower": "#f4d24a", "flower_p": "#e86a8a",
    "rock": "#8a8c90", "rock_d": "#62656c", "rock_red": "#b7552a", "rock_red_d": "#8a3a1f",
    "moss": "#4d8a2f", "ice": "#d6ecfa", "ice_blue": "#7fb8e0", "ice_deep": "#4c86b8",
    "stone": "#9a958a", "stone_d": "#6e6a63", "wood": "#8a5c31", "wood_d": "#5e3d20",
    "concrete": "#8d8f8e", "concrete_d": "#5e6164", "rust": "#8c4a25", "hazard": "#e0b020",
    "neon_wall": "#2a2147", "neon_wall2": "#3b2c5e", "neon_dark": "#141127",
    "buoy": "#c8281c",
}.items()}

GLOWS = {
    "glow_cyan": ("#35e6ff", 5.0), "glow_magenta": ("#ff2fc0", 5.0),
    "glow_red": ("#ff2a1a", 6.0), "glow_green": ("#3cff6a", 6.0),
    "glow_violet": ("#9a4cff", 6.0), "glow_amber": ("#ffae33", 3.5),
}

SURFACES = {  # name: (roughness, metallic, backface_culling)
    "terrain": (0.95, 0.0, True), "matte": (0.85, 0.0, True), "foliage": (0.8, 0.0, False),
    "metal": (0.38, 0.6, True), "gloss": (0.1, 0.15, True),
    "waterfall": (0.2, 0.0, False), "foam": (0.9, 0.0, False),
}


def material(key):
    if key in MAT_CACHE:
        return MAT_CACHE[key]
    m = bpy.data.materials.new("rr_" + key)
    m.use_nodes = True
    # Node names are UI-localized (PT-BR here); resolve by type instead.
    b = next(n for n in m.node_tree.nodes if n.bl_idname == "ShaderNodeBsdfPrincipled")
    if key in GLOWS:
        hexcode, strength = GLOWS[key]
        col = lin(hexcode)
        b.inputs["Base Color"].default_value = (col[0] * 0.3, col[1] * 0.3, col[2] * 0.3, 1.0)
        b.inputs["Emission Color"].default_value = (*col, 1.0)
        b.inputs["Emission Strength"].default_value = strength
    else:
        rough, metal, cull = SURFACES[key]
        b.inputs["Roughness"].default_value = rough
        b.inputs["Metallic"].default_value = metal
        vc = m.node_tree.nodes.new("ShaderNodeVertexColor")
        vc.layer_name = "Col"
        m.node_tree.links.new(vc.outputs["Color"], b.inputs["Base Color"])
        m.use_backface_culling = cull
    MAT_CACHE[key] = m
    return m


def rot(x=0.0, y=0.0, z=0.0):
    return (math.radians(x), math.radians(y), math.radians(z))


def _tr(loc, r=None, scale=None):
    m = Matrix.Translation(Vector(loc))
    if r:
        m = m @ Matrix.Rotation(r[2], 4, "Z") @ Matrix.Rotation(r[1], 4, "Y") @ Matrix.Rotation(r[0], 4, "X")
    if scale:
        m = m @ Matrix.Diagonal(Vector((scale[0], scale[1], scale[2], 1.0)))
    return m


class Geo:
    """Accumulates vertex-colored primitives into one mesh. `xf` places baked props."""

    def __init__(self, seed=1):
        self.bm = bmesh.new()
        self.col = self.bm.loops.layers.float_color.new("Col")
        self.uv = self.bm.loops.layers.uv.new("UVMap")
        self.mats = []
        self.rng = random.Random(seed)
        self.xf = Matrix.Identity(4)

    def _mi(self, key):
        m = material(key)
        if m not in self.mats:
            self.mats.append(m)
        return self.mats.index(m)

    def paint(self, faces, mat, color, vary=0.06, top=None):
        """color: RGB or callable(center, normal). `top` tints upward-facing faces."""
        mi = self._mi(mat)
        for f in faces:
            f.normal_update()
            c = color(f.calc_center_median(), f.normal) if callable(color) else color
            if top is not None and f.normal.z > 0.55:
                c = top
            k = 1.0 + self.rng.uniform(-vary, vary)
            f.material_index = mi
            for loop in f.loops:
                loop[self.col] = (c[0] * k, c[1] * k, c[2] * k, 1.0)

    def _finish(self, verts, m, mat, color, vary=0.06, top=None):
        bmesh.ops.transform(self.bm, matrix=self.xf @ m, verts=verts)
        faces = {f for v in verts for f in v.link_faces}
        self.paint(sorted(faces, key=lambda f: f.calc_center_median().to_tuple(3)), mat, color, vary, top)

    def box(self, mat, color, loc, size, r=None, **kw):
        v = bmesh.ops.create_cube(self.bm, size=1.0)["verts"]
        self._finish(v, _tr(loc, r, size), mat, color, **kw)

    def cyl(self, mat, color, loc, radius, depth, seg=8, r=None, r2=None, scale=None, **kw):
        v = bmesh.ops.create_cone(
            self.bm, cap_ends=True, cap_tris=False, segments=seg,
            radius1=radius, radius2=radius if r2 is None else r2, depth=depth)["verts"]
        self._finish(v, _tr(loc, r, scale), mat, color, **kw)

    def sphere(self, mat, color, loc, radius, sub=1, scale=None, rough=0.0, r=None, **kw):
        """rough > 0 displaces vertices radially (rocks, leaf clumps)."""
        v = bmesh.ops.create_icosphere(self.bm, subdivisions=sub, radius=radius)["verts"]
        if rough:
            off = Vector((self.rng.uniform(0, 50), self.rng.uniform(0, 50), self.rng.uniform(0, 50)))
            for vert in v:
                vert.co *= 1.0 + rough * noise.noise(vert.co * (1.6 / radius) + off) * 1.8 \
                    + self.rng.uniform(-rough, rough) * 0.35
        self._finish(v, _tr(loc, r, scale), mat, color, **kw)

    def face(self, mat, color, points, uvs=None, **kw):
        f = self.bm.faces.new([self.bm.verts.new(self.xf @ Vector(p)) for p in points])
        if uvs:
            for loop, uv in zip(f.loops, uvs):
                loop[self.uv].uv = uv
        self.paint([f], mat, color, **kw)
        return f

    def loft(self, mat, color, rings, cap=True, **kw):
        """Closed tube through rings (lists of points with equal length)."""
        vr = [[self.bm.verts.new(self.xf @ Vector(p)) for p in ring] for ring in rings]
        faces = []
        n = len(vr[0])
        for a, b in zip(vr, vr[1:]):
            for i in range(n):
                faces.append(self.bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i])))
        if cap:
            faces.append(self.bm.faces.new(list(reversed(vr[0]))))
            faces.append(self.bm.faces.new(vr[-1]))
        bmesh.ops.recalc_face_normals(self.bm, faces=faces)
        self.paint(faces, mat, color, **kw)

    def prism(self, mat, color, outline, offset, **kw):
        """Extruded polygon: `outline` points swept by the `offset` vector."""
        o = Vector(offset)
        self.loft(mat, color, [[Vector(p) - o * 0.5 for p in outline],
                               [Vector(p) + o * 0.5 for p in outline]], **kw)

    def object(self, name):
        me = bpy.data.meshes.new(name)
        self.bm.to_mesh(me)
        self.bm.free()
        for p in me.polygons:
            p.use_smooth = False
        for m in self.mats:
            me.materials.append(m)
        me.color_attributes.active_color_index = 0
        ob = bpy.data.objects.new(name, me)
        bpy.context.scene.collection.objects.link(ob)
        return ob


def placed(g, loc, scale, fn, yaw=None):
    """Bake builder `fn(g)` at a position with random yaw."""
    old = g.xf
    a = g.rng.uniform(0, math.tau) if yaw is None else yaw
    g.xf = old @ _tr(loc, (0, 0, a), (scale, scale, scale))
    fn(g)
    g.xf = old


# ================================================================ nature
def ring(center, radius_x, radius_z, n, axis="z", phase=0.0, sq=1.0):
    """Ring of points; `sq` < 1 gives a squarer (superellipse) section."""
    pts = []
    for i in range(n):
        a = phase + math.tau * i / n
        c, s = math.cos(a), math.sin(a)
        c = math.copysign(abs(c) ** sq, c)
        s = math.copysign(abs(s) ** sq, s)
        if axis == "z":
            pts.append((center[0] + c * radius_x, center[1] + s * radius_z, center[2]))
        else:  # ring in the XZ plane (body along Y)
            pts.append((center[0] + c * radius_x, center[1], center[2] + s * radius_z))
    return pts


def trunk(g, points, radii, color=None, seg=6):
    g.loft("matte", color or C["bark"], [ring(p, r, r, seg) for p, r in zip(points, radii)], vary=0.15)


def canopy(g, center, radius, color, squash=0.75, sub=2):
    def shade(c, n):
        k = 0.72 + 0.45 * max(0.0, n.z) + 0.1 * min(0.0, n.z)
        return (color[0] * k, color[1] * k, color[2] * k)
    g.sphere("foliage", shade, center, radius, sub, scale=(1.0, 1.0, squash), rough=0.22, vary=0.12)


def tree_jungle_a(g, sub=2):
    """Wide umbrella crown on a bent trunk with branches."""
    trunk(g, [(0, 0, -0.3), (0.15, 0, 1.3), (-0.05, 0.1, 2.5), (0.1, 0.1, 3.4)], [0.38, 0.25, 0.2, 0.12])
    for tip in ((1.3, 0.4, 3.3), (-1.2, -0.5, 3.0), (-0.2, 1.2, 3.2)):
        trunk(g, [(0.0, 0.05, 2.1), tip], [0.13, 0.06], seg=4)
    for c, r, col in (((0.1, 0.1, 4.0), 1.55, C["leaf_a"]), ((1.4, 0.4, 3.6), 1.0, C["leaf_b"]),
                      ((-1.3, -0.5, 3.35), 1.05, C["leaf_dark"]), ((-0.2, 1.35, 3.5), 0.9, C["leaf_a"]),
                      ((0.3, -1.0, 3.5), 0.85, C["leaf_lime"])):
        canopy(g, c, r, col, 0.62, sub)


def tree_jungle_b(g, sub=2):
    """Tall layered tree."""
    trunk(g, [(0, 0, -0.3), (-0.1, 0, 2.0), (0.1, 0.05, 4.0), (0.0, 0, 5.0)], [0.34, 0.22, 0.16, 0.08])
    for c, r, col in (((0.0, 0.0, 5.3), 1.1, C["leaf_b"]), ((0.6, 0.3, 4.2), 1.2, C["leaf_a"]),
                      ((-0.7, -0.3, 3.5), 1.05, C["leaf_dark"]), ((0.2, -0.6, 2.9), 0.75, C["leaf_b"])):
        canopy(g, c, r, col, 0.7, sub)


def frond(g, base, angle, length, lift, color, width=0.55, segs=6):
    """Drooping serrated leaf with a raised midrib."""
    d = Vector((math.cos(angle), math.sin(angle), 0))
    side = Vector((-d.y, d.x, 0))
    pts = []
    for i in range(segs + 1):
        t = i / segs
        p = Vector(base) + d * length * t + Vector((0, 0, lift * math.sin(t * math.pi * 0.8) - t * t * length * 0.35))
        w = width * math.sin(math.pi * min(0.95, t * 0.85 + 0.08)) * (1.0 if i % 2 else 0.72)
        pts.append((p + side * w - Vector((0, 0, w * 0.45)), p, p - side * w - Vector((0, 0, w * 0.45))))
    for (l0, m0, r0), (l1, m1, r1) in zip(pts, pts[1:]):
        g.face("foliage", color, (l0, m0, m1, l1), vary=0.12)
        g.face("foliage", color, (m0, r0, r1, m1), vary=0.12)


def palm_tree(g):
    spine = [(0, 0, -0.3), (0.12, 0, 1.0), (0.38, 0, 2.3), (0.78, 0, 3.4), (1.25, 0, 4.3)]
    for i, (a, b) in enumerate(zip(spine, spine[1:])):
        r = 0.26 - i * 0.035
        trunk(g, [a, b], [r, r * 0.72], C["bark_l"] if i % 2 else C["bark"])
    top = (1.25, 0, 4.35)
    for i in range(9):
        a = i * math.tau / 9 + g.rng.uniform(-0.2, 0.2)
        frond(g, top, a, g.rng.uniform(2.1, 2.7), g.rng.uniform(0.6, 1.2),
              C["palm"] if i % 2 else C["palm_l"])
    for i in range(3):
        a = i * 2.1
        g.sphere("matte", C["bark"], (1.25 + math.cos(a) * 0.22, math.sin(a) * 0.22, 4.1), 0.17)


def bush(g, flowers=False, color=None):
    color = color or C["leaf_a"]
    for i in range(4):
        a = i * 1.7
        canopy(g, (math.cos(a) * 0.55 * (i > 0), math.sin(a) * 0.55 * (i > 0), 0.35),
               0.68 if i == 0 else 0.48, color if i % 2 == 0 else C["leaf_lime"], 0.8, 2)
    if flowers:
        col = C["flower"] if g.rng.random() < 0.6 else C["flower_p"]
        for _ in range(14):
            a, rr = g.rng.uniform(0, math.tau), g.rng.uniform(0.1, 0.75)
            g.sphere("matte", col, (math.cos(a) * rr, math.sin(a) * rr, 0.95 - rr * 0.45), 0.09)


def grass_tuft(g, color):
    for _ in range(7):
        a = g.rng.uniform(0, math.tau)
        d = Vector((math.cos(a), math.sin(a), 0))
        s = Vector((-d.y, d.x, 0)) * 0.07
        base = d * g.rng.uniform(0, 0.2)
        tip = base + d * g.rng.uniform(0.2, 0.5) + Vector((0, 0, g.rng.uniform(0.4, 0.85)))
        g.face("foliage", color, (base - s, base + s, tip), vary=0.15)


def tree_pine(g):
    trunk(g, [(0, 0, -0.3), (0, 0, 1.6)], [0.24, 0.17])
    for z, r, h in ((1.0, 1.45, 1.6), (2.0, 1.15, 1.45), (2.95, 0.85, 1.3), (3.8, 0.55, 1.15)):
        n = 14
        low = []
        for i in range(n):
            a = math.tau * i / n
            rr = r * (1.0 if i % 2 == 0 else 0.68) * g.rng.uniform(0.9, 1.08)
            low.append((math.cos(a) * rr, math.sin(a) * rr, z + (0.0 if i % 2 == 0 else 0.22)))
        mid = [(x * 0.55, y * 0.55, z + h * 0.45) for x, y, _ in low]
        tip = [(x * 0.02, y * 0.02, z + h) for x, y, _ in low]
        g.loft("foliage", C["pine"], [low, mid], cap=False, vary=0.1)
        g.loft("foliage", C["snow"], [mid, tip], cap=False, vary=0.04)


def rock(g, base_col, dark_col, top=None, radius=1.0, scale=(1.1, 1.0, 0.85)):
    def strata(c, n):
        return dark_col if int((c.z + 10.0) * 3.2) % 3 == 0 else base_col
    g.sphere("matte", strata, (0, 0, radius * 0.45), radius, 2, scale=scale, rough=0.3, top=top, vary=0.1)
    for _ in range(3):
        a = g.rng.uniform(0, math.tau)
        g.sphere("matte", base_col, (math.cos(a) * radius, math.sin(a) * radius, 0.05),
                 radius * g.rng.uniform(0.22, 0.42), 1, rough=0.3, vary=0.12)


def rock_a(g):
    rock(g, C["rock"], C["rock_d"], C["moss"])


def rock_b(g):
    rock(g, C["rock_red"], C["rock_red_d"], scale=(1.0, 1.0, 1.2))


def ice_rock(g):
    rock(g, C["ice_blue"], C["ice_deep"], C["snow"])


def ice_spike(g):
    for x, y, r, h, lean in ((0, 0, 0.9, 4.6, 4), (0.85, 0.3, 0.55, 2.7, 18), (-0.7, -0.4, 0.45, 2.0, -20)):
        g.cyl("gloss", C["ice"], (x, y, h * 0.5 - 0.2), r, h, 6, r=rot(0, lean, 0), r2=0.02, vary=0.14)
    g.sphere("matte", C["snow"], (0, 0, 0.0), 1.1, 2, scale=(1.3, 1.2, 0.3), rough=0.2)


def mesa_rock(g):
    z, radius = -0.3, 2.7
    for i in range(6):
        h = g.rng.uniform(0.6, 1.1)
        r = radius * g.rng.uniform(0.86, 1.06)
        g.cyl("matte", C["rock_red"] if i % 2 else C["rock_red_d"], (0, 0, z + h * 0.5), r, h, 10,
              r2=r * 0.92, r=rot(0, 0, i * 23), top=C["rock_red"])
        z += h
        radius *= 0.9


def cactus(g):
    def pole(x, y, z0, h, r):
        g.cyl("matte", C["cactus"], (x, y, z0 + h * 0.5), r, h, 8, vary=0.14)
        g.sphere("matte", C["cactus"], (x, y, z0 + h), r, 1, vary=0.14)
    pole(0, 0, -0.2, 3.2, 0.34)
    for s, z0, h in ((-1, 1.2, 1.1), (1, 1.7, 0.9)):
        g.cyl("matte", C["cactus"], (s * 0.45, 0, z0), 0.2, 0.7, 7, r=rot(0, 90, 0))
        pole(s * 0.8, 0, z0, h, 0.21)
    g.sphere("matte", C["flower_p"], (0, 0, 3.42), 0.13)


def desert_shrub(g):
    for i in range(11):
        a = g.rng.uniform(0, math.tau)
        frond(g, (0, 0, 0.1), a, g.rng.uniform(0.7, 1.2), g.rng.uniform(0.5, 0.9),
              C["shrub"] if i % 3 else C["cactus"], 0.16, 4)
    for _ in range(5):
        g.sphere("matte", C["flower"], (g.rng.uniform(-0.4, 0.4), g.rng.uniform(-0.4, 0.4), 0.75), 0.1)


def crystal_neon(g):
    for x, y, r, h, lean, mat in ((0, 0, 0.5, 3.2, 0, "glow_cyan"), (0.6, 0.3, 0.3, 1.9, 22, "glow_magenta"),
                                  (-0.5, -0.2, 0.26, 1.5, -26, "glow_violet")):
        g.cyl(mat, C["white"], (x, y, h * 0.4), r, h * 0.8, 6, r=rot(0, lean, 0), r2=r * 0.85)
        g.cyl(mat, C["white"], (x + math.sin(math.radians(lean)) * h * 0.5, y, h * 0.9),
              r * 0.85, h * 0.25, 6, r=rot(0, lean, 0), r2=0.0)
    g.sphere("matte", C["neon_wall"], (0, 0, 0), 0.9, 1, scale=(1.2, 1.1, 0.35), rough=0.3)


# ================================================================ buildings
def windows(g, center, width, height, facing, mat, cols, rows):
    """Lit window grid on a wall whose outward normal is `facing` (x/-x/y/-y axis)."""
    fx, fy = facing
    for r in range(rows):
        for c in range(cols):
            if g.rng.random() < 0.25:
                continue
            u = (c + 0.5) / cols * width - width * 0.5
            z = center[2] - height * 0.5 + (r + 0.5) / rows * height
            loc = (center[0] + (-fy) * u, center[1] + fx * u, z)
            size = (0.08 if fx else width / cols * 0.6, width / cols * 0.6 if fx else 0.08, height / rows * 0.5)
            g.box(mat, C["white"], loc, size)


def factory_block(g):
    g.box("matte", C["concrete_d"], (0, 0, 2.0), (7.6, 5.6, 4.4))
    g.box("metal", C["steel_d"], (0, 0, 4.3), (7.9, 5.9, 0.3))
    for i in range(3):  # sawtooth roof
        x = -2.4 + i * 2.4
        g.prism("metal", C["rust"], [(x - 1.1, 0, 4.4), (x + 1.1, 0, 4.4), (x + 1.1, 0, 5.6)], (0, 5.4, 0))
    for x, y, h in ((2.8, 1.9, 4.2), (-2.8, -1.9, 5.4)):
        g.cyl("matte", C["concrete"], (x, y, 4.2 + h * 0.5), 0.55, h, 10, r2=0.4)
        g.cyl("matte", C["red"], (x, y, 4.2 + h), 0.46, 0.5, 10)
    for f in ((0, -1), (0, 1)):
        windows(g, (0, f[1] * 2.83, 2.2), 6.6, 2.4, f, "glow_amber", 7, 3)
    for f in ((-1, 0), (1, 0)):
        windows(g, (f[0] * 3.83, 0, 2.2), 4.6, 2.4, f, "glow_amber", 5, 3)
    g.cyl("metal", C["steel"], (0, 3.2, 1.0), 0.3, 8.0, 8, r=rot(0, 90, 0))


def neon_tower(g, w, d, h, accent):
    g.box("matte", C["neon_wall2"], (0, 0, h * 0.5), (w, d, h))
    g.box("metal", C["neon_dark"], (0, 0, h + 0.2), (w * 1.08, d * 1.08, 0.4))
    g.box(accent, C["white"], (0, 0, h + 0.45), (w * 1.1, d * 1.1, 0.08))
    mat = "glow_cyan" if accent != "glow_cyan" else "glow_violet"
    for f, half, span in (((-1, 0), w, d), ((1, 0), w, d), ((0, -1), d, w), ((0, 1), d, w)):
        loc = (f[0] * (half * 0.5 + 0.03), f[1] * (half * 0.5 + 0.03), h * 0.5)
        windows(g, loc, span * 0.85, h * 0.8, f, mat, 3, max(3, int(h / 1.1)))
    g.cyl("metal", C["steel"], (w * 0.25, 0, h + 1.2), 0.06, 1.8, 4)
    g.sphere("glow_red", C["white"], (w * 0.25, 0, h + 2.15), 0.11)


def neon_sign(g):
    g.box("metal", C["graphite"], (0, 0, 2), (0.35, 0.35, 4.0))
    g.box("matte", C["neon_dark"], (0, 0, 4.4), (4.4, 0.3, 3.0))
    for face in (-1, 1):
        y = face * 0.19
        for z in (3.05, 5.75):
            g.box("glow_magenta", C["white"], (0, y, z), (4.2, 0.08, 0.1))
        for x in (-2.05, 2.05):
            g.box("glow_magenta", C["white"], (x, y, 4.4), (0.1, 0.08, 2.8))
        # abstract glyphs, no real brand or lettering
        for i in range(5):
            x = -1.5 + i * 0.75
            g.box("glow_cyan", C["white"], (x, y, 4.4 + 0.35 * math.sin(i * 2.1)), (0.16, 0.08, 1.1))
            g.box("glow_cyan", C["white"], (x + 0.18, y, 4.9 - (i % 3) * 0.5), (0.45, 0.08, 0.14))


def tower_comms(g):
    height = 7.0
    for sx in (-1, 1):
        for sy in (-1, 1):
            g.loft("metal", C["steel"], [ring((sx * 1.2, sy * 1.2, -0.2), 0.11, 0.11, 4),
                                         ring((sx * 0.35, sy * 0.35, height), 0.08, 0.08, 4)])
    for i in range(5):
        z = i * 1.4
        half = 1.2 - z / height * 0.85
        for s in (-1, 1):
            g.box("metal", C["red"] if i % 2 else C["white"], (0, s * half, z + 0.1), (half * 2, 0.09, 0.09))
            g.box("metal", C["red"] if i % 2 else C["white"], (s * half, 0, z + 0.1), (0.09, half * 2, 0.09))
            tilt = math.atan2(1.3, half * 2)
            ln = math.hypot(1.3, half * 1.9)
            g.box("metal", C["steel_d"], (0, s * half * 0.93, z + 0.75), (ln, 0.06, 0.06), r=(0, -tilt, 0))
            g.box("metal", C["steel_d"], (s * half * 0.93, 0, z + 0.75), (0.06, ln, 0.06), r=(tilt, 0, 0))
    g.box("metal", C["graphite"], (0, 0, height), (1.3, 1.3, 0.2))
    for a in (0, 120, 240):
        g.cyl("matte", C["white"], (math.cos(math.radians(a)) * 0.6, math.sin(math.radians(a)) * 0.6, 6.3),
              0.35, 0.14, 10, r=rot(90, 0, a + 90))
    g.cyl("metal", C["steel"], (0, 0, height + 0.9), 0.06, 1.6, 4)
    g.sphere("glow_red", C["white"], (0, 0, height + 1.75), 0.16)


def watchtower(g):
    g.cyl("matte", C["stone_d"], (0, 0, 0.3), 2.1, 1.0, 10, r2=1.9)
    z = 0.8
    for i in range(7):
        r = 1.6 - i * 0.05
        g.cyl("matte", C["stone"] if i % 2 else C["stone_d"], (0, 0, z + 0.4), r, 0.8, 10,
              r=rot(0, 0, i * 18), vary=0.14)
        z += 0.8
    g.cyl("matte", C["stone_d"], (0, 0, z + 0.2), 1.9, 0.45, 10)
    for i in range(10):
        a = i * math.tau / 10
        g.box("matte", C["stone"], (math.cos(a) * 1.7, math.sin(a) * 1.7, z + 0.75), (0.45, 0.55, 0.65),
              r=(0, 0, a))
    g.box("matte", C["graphite"], (0, 0, z + 1.0), (1.5, 1.5, 1.1))
    for f in ((-1, 0), (1, 0), (0, -1), (0, 1)):
        g.box("glow_amber", C["white"], (f[0] * 0.77, f[1] * 0.77, z + 1.1),
              (0.06 if f[0] else 0.7, 0.06 if f[1] else 0.7, 0.3))
    g.cyl("matte", C["red"], (0, 0, z + 2.0), 1.35, 0.9, 4, r=rot(0, 0, 45), r2=0.05)


def radar_dish(g):
    g.cyl("matte", C["concrete"], (0, 0, 0.45), 1.3, 1.1, 8, r2=1.0)
    g.cyl("metal", C["steel_d"], (0, 0, 1.5), 0.25, 1.1, 8)
    old = g.xf
    g.xf = old @ _tr((0, 0, 2.5), rot(35, 0, 0))
    profile = ((0.08, 0.0), (0.7, 0.14), (1.2, 0.42), (1.5, 0.75))
    g.loft("metal", C["white"], [ring((0, 0, z), r, r, 14) for r, z in profile], cap=False)
    g.loft("metal", C["steel_d"], [ring((0, 0, z - 0.07), r, r, 14) for r, z in profile], cap=False)
    g.cyl("metal", C["steel"], (0, 0, 0.75), 0.05, 1.5, 4)
    g.sphere("glow_red", C["white"], (0, 0, 1.55), 0.13)
    g.xf = old


def fuel_depot(g):
    g.box("matte", C["concrete_d"], (0, 0, 0.1), (6.2, 4.2, 0.7))
    for y in (-1.0, 1.0):
        g.cyl("metal", C["white"], (-0.6, y, 1.45), 0.85, 3.8, 12, r=rot(0, 90, 0))
        for x in (-2.3, -0.6, 1.1):
            g.cyl("matte", C["orange"], (x, y, 1.45), 0.89, 0.28, 12, r=rot(0, 90, 0))
    g.cyl("metal", C["steel"], (2.2, 0, 1.7), 0.65, 2.6, 10)
    g.sphere("metal", C["steel"], (2.2, 0, 3.0), 0.65, 2, scale=(1, 1, 0.55))
    g.cyl("metal", C["rust"], (0.6, 0, 2.45), 0.11, 3.4, 6, r=rot(0, 90, 0))
    for y in (-2.0, 2.0):
        g.box("metal", C["hazard"], (0, y, 0.7), (5.8, 0.08, 0.1))
        for x in range(-3, 4):
            g.box("metal", C["graphite"], (x * 0.95, y, 0.55), (0.08, 0.08, 0.4))
    g.box("glow_cyan", C["white"], (-0.6, -1.88, 1.45), (2.0, 0.06, 0.18))


def bridge_stone(g):
    span = 38.0
    g.box("matte", C["stone"], (0, 0, 0.0), (span, 4.2, 0.55))
    for s in (-1, 1):
        g.box("matte", C["stone_d"], (0, s * 2.0, 0.5), (span, 0.35, 0.5))
        for i in range(20):
            g.box("matte", C["stone"], (-18 + i * 1.9, s * 2.0, 0.95), (0.8, 0.45, 0.4), vary=0.15)
    piers = (-18.0, -6.2, 6.2, 18.0)
    for x in piers:
        g.box("matte", C["stone_d"], (x, 0, -2.2), (1.5, 4.4, 4.2))
        g.cyl("matte", C["stone"], (x, 0, -2.9), 0.85, 4.8, 4, r=rot(0, 0, 0), scale=(1.0, 3.2, 1.0))
    for a, b in zip(piers, piers[1:]):
        cx, rx = (a + b) * 0.5, (b - a) * 0.5 - 0.6
        n = 12
        for i in range(n):
            t = math.pi * (i + 0.5) / n
            x, z = cx - math.cos(t) * rx, -2.9 + math.sin(t) * 2.35
            ang = math.atan2(2.35 * math.cos(t), rx * math.sin(t))
            g.box("matte", C["stone"] if i % 2 else C["stone_d"], (x, 0, z), (math.pi * rx / n * 1.15, 4.0, 0.55),
                  r=(0, -ang, 0), vary=0.12)
            fill = -0.25 - z
            if fill > 0.5:
                g.box("matte", C["stone"], (x, 0, z + fill * 0.5 + 0.2), (rx * 2 / n * 1.1, 3.8, fill - 0.2), vary=0.12)


def bridge_metal(g):
    span = 38.0
    g.box("metal", C["graphite"], (0, 0, 0), (span, 5.0, 0.35))
    for s in (-1, 1):
        y = s * 2.45
        g.box("metal", C["steel"], (0, y, 2.2), (span - 4.0, 0.25, 0.25))
        g.box("metal", C["steel"], (0, y, 0.2), (span, 0.28, 0.35))
        n = 14
        step = (span - 4.0) / n
        for i in range(n + 1):
            x = -(span - 4.0) / 2 + i * step
            g.box("metal", C["steel"], (x, y, 1.2), (0.16, 0.16, 2.1))
            if i < n:
                ang = math.atan2(2.0, step) * (1 if i % 2 else -1)
                g.box("metal", C["steel_d"], (x + step * 0.5, y, 1.2), (math.hypot(step, 2.0), 0.12, 0.12),
                      r=(0, -ang, 0))
    for i in range(19):
        g.box("matte", C["hazard"] if i % 2 else C["black"], (-18 + i * 2.0, -2.53, -0.05), (2.0, 0.05, 0.28))
    for x in (-17.0, -7.0, 7.0, 17.0):
        g.box("matte", C["concrete"], (x, 0, -2.3), (1.4, 3.6, 4.4))
        g.box("matte", C["concrete_d"], (x, 0, -0.4), (2.0, 4.8, 0.5))
    for x in (-12.0, 0.0, 12.0):
        g.sphere("glow_red", C["white"], (x, -2.45, 2.45), 0.14)


def bridge_wood(g):
    for i in range(48):
        x = -18.8 + i * 0.8
        g.box("matte", C["wood"] if i % 3 else C["wood_d"], (x, g.rng.uniform(-0.08, 0.08), g.rng.uniform(-0.03, 0.03)),
              (0.72, 4.0, 0.22), vary=0.2)
    for s in (-1, 1):
        g.box("matte", C["wood_d"], (0, s * 1.6, -0.3), (38, 0.35, 0.45))
        g.box("matte", C["wood"], (0, s * 1.95, 1.0), (38, 0.16, 0.14))
        for i in range(16):
            g.box("matte", C["wood_d"], (-18.0 + i * 2.4, s * 1.95, 0.5), (0.18, 0.18, 1.1))
    for x in (-15.0, -5.0, 5.0, 15.0):
        for s in (-1, 1):
            g.cyl("matte", C["wood_d"], (x, s * 1.5, -2.3), 0.3, 4.4, 8)
        g.box("matte", C["wood"], (x, 0, -1.8), (0.2, 3.9, 0.2), r=rot(35, 0, 0))
        g.box("matte", C["wood"], (x, 0, -1.8), (0.2, 3.9, 0.2), r=rot(-35, 0, 0))


def buoy(g):
    g.cyl("matte", C["buoy"], (0, 0, 0.35), 0.62, 0.7, 12, r2=0.55)
    g.cyl("matte", C["white"], (0, 0, 0.85), 0.55, 0.3, 12, r2=0.42)
    g.cyl("matte", C["buoy"], (0, 0, 1.15), 0.42, 0.3, 12, r2=0.25)
    for a in (0, 90, 180, 270):
        g.cyl("metal", C["graphite"], (math.cos(math.radians(a)) * 0.2, math.sin(math.radians(a)) * 0.2, 1.55),
              0.03, 0.55, 4)
    g.sphere("glow_red", C["white"], (0, 0, 1.88), 0.15)


# ================================================================ aircraft
def body(g, mat, color, stations, n=12, sq=0.8, cap=True):
    """Fuselage along Y from (y, half_width, half_height, z_center) stations."""
    g.loft(mat, color, [ring((0, y, z), w, h, n, "y", math.pi / n, sq) for y, w, h, z in stations], cap=cap)


def wing(g, mat, color, outline_xy, z, thick, mirror=(-1, 1), **kw):
    for s in mirror:
        g.prism(mat, color, [(s * x, y, z) for x, y in outline_xy], (0, 0, thick), **kw)


def build_raptor_x():
    """Player fighter, nose toward +Y (Godot -Z)."""
    g = Geo(3)

    def livery(c, n):
        if n.z < -0.35:
            return C["graphite"]
        if c.y > 2.55:
            return C["graphite"]
        if 1.85 < c.y < 2.25 or (n.z > 0.5 and abs(c.x) < 0.14 and c.y < -0.2):
            return C["white"]
        return C["orange"] if n.z > -0.05 else C["white"]

    body(g, "metal", livery, [(3.05, 0.02, 0.02, -0.08), (2.55, 0.16, 0.11, -0.05), (1.8, 0.3, 0.22, 0.0),
                              (0.9, 0.44, 0.33, 0.04), (-0.2, 0.55, 0.34, 0.03), (-1.2, 0.5, 0.29, 0.02),
                              (-2.1, 0.3, 0.17, 0.05)])
    # canopy + frame
    body(g, "gloss", C["canopy"], [(1.8, 0.02, 0.02, 0.2), (1.25, 0.2, 0.2, 0.3), (0.6, 0.27, 0.3, 0.34),
                                  (-0.1, 0.19, 0.2, 0.34), (-0.6, 0.03, 0.04, 0.32)], 10, 1.0)
    g.box("metal", C["graphite"], (0, 0.15, 0.66), (0.42, 0.07, 0.05))
    g.box("glow_cyan", C["white"], (0, 0.95, 0.62), (0.03, 0.5, 0.02), r=rot(-9, 0, 0))
    # main wings, leading edge stripe, panel insets
    wing(g, "metal", C["orange"], [(0.4, 0.55), (3.0, -1.05), (3.0, -1.6), (1.5, -1.45), (0.4, -1.55)], -0.06, 0.11)
    wing(g, "metal", C["white"], [(0.55, 0.5), (3.0, -1.0), (3.0, -1.18), (0.55, 0.2)], -0.04, 0.125)
    wing(g, "metal", C["graphite"], [(1.0, -0.75), (2.1, -1.15), (2.1, -1.28), (1.0, -1.1)], 0.005, 0.02)
    # canards
    wing(g, "metal", C["white"], [(0.25, 1.85), (1.15, 1.25), (1.15, 1.02), (0.3, 1.2)], 0.02, 0.07)
    for s in (-1, 1):
        # side intakes
        g.loft("metal", C["white"], [ring((s * 0.66, 0.75, -0.04), 0.2, 0.2, 8, "y", math.pi / 8, 0.6),
                                     ring((s * 0.68, -0.6, -0.02), 0.3, 0.27, 8, "y", math.pi / 8, 0.7),
                                     ring((s * 0.62, -1.9, 0.0), 0.3, 0.27, 8, "y", math.pi / 8, 0.9)])
        g.box("matte", C["black"], (s * 0.66, 0.77, -0.04), (0.28, 0.06, 0.26))
        # engines and nozzles
        g.cyl("metal", C["steel_d"], (s * 0.62, -2.08, 0.0), 0.31, 0.42, 12, r=rot(90, 0, 0))
        g.cyl("metal", C["black"], (s * 0.62, -2.38, 0.0), 0.29, 0.22, 12, r=rot(90, 0, 0), r2=0.25)
        g.cyl("glow_cyan", C["white"], (s * 0.62, -2.5, 0.0), 0.2, 0.05, 12, r=rot(90, 0, 0))
        # canted tail fins
        lean = 0.32
        fin = [(s * 0.55, -0.9, 0.18), (s * (0.55 + lean), -2.0, 1.05), (s * (0.55 + lean), -2.45, 1.05),
               (s * 0.55, -2.1, 0.18)]
        g.prism("metal", C["orange"], fin, (0.09, 0, 0))
        g.prism("metal", C["white"], [(s * 0.76, -1.66, 0.75), (s * 0.87, -2.0, 1.07), (s * 0.87, -2.46, 1.07),
                                      (s * 0.76, -2.33, 0.75)], (0.11, 0, 0))
        # wing tip pods + nav lights
        g.cyl("metal", C["graphite"], (s * 3.02, -1.3, -0.06), 0.09, 1.1, 8, r=rot(90, 0, 0))
        g.sphere("glow_red" if s < 0 else "glow_green", C["white"], (s * 3.02, -0.72, -0.06), 0.085)
        # missiles
        for x in (1.35, 2.0):
            g.cyl("metal", C["white"], (s * x, -0.75, -0.26), 0.08, 1.05, 8, r=rot(90, 0, 0))
            g.cyl("metal", C["orange_d"], (s * x, -0.15, -0.26), 0.08, 0.18, 8, r=rot(-90, 0, 0), r2=0.01)
            g.box("metal", C["graphite"], (s * x, -0.85, -0.15), (0.05, 0.5, 0.14))
    g.box("glow_cyan", C["white"], (0, -1.75, 0.31), (0.1, 0.45, 0.04))
    return g.object("raptor_x")


def build_enemy(kind):
    """Enemies face -Y (toward the player once exported)."""
    g = Geo(5)
    if kind == "interceptor":
        body(g, "metal", lambda c, n: C["red"] if n.z > -0.1 else C["graphite"],
             [(-1.9, 0.02, 0.02, -0.05), (-0.9, 0.22, 0.17, 0.0), (0.2, 0.34, 0.25, 0.02), (1.1, 0.22, 0.16, 0.02)])
        body(g, "gloss", C["black"], [(-0.9, 0.02, 0.02, 0.14), (-0.4, 0.15, 0.17, 0.2), (0.2, 0.03, 0.04, 0.22)], 8, 1.0)
        wing(g, "metal", C["red_d"], [(0.22, -0.2), (1.75, 0.75), (1.75, 1.15), (0.22, 0.85)], -0.02, 0.09)
        wing(g, "metal", C["graphite"], [(0.2, -1.1), (0.75, -0.8), (0.75, -0.65), (0.2, -0.65)], 0.0, 0.05)
        for s in (-1, 1):
            g.prism("metal", C["red"], [(s * 0.2, 0.4, 0.15), (s * 0.55, 1.15, 0.75), (s * 0.55, 1.4, 0.75),
                                        (s * 0.2, 1.1, 0.15)], (0.07, 0, 0))
            g.sphere("glow_red", C["white"], (s * 1.75, 0.85, -0.02), 0.08)
        g.cyl("glow_amber", C["white"], (0, 1.14, 0.02), 0.15, 0.07, 10, r=rot(90, 0, 0))
    elif kind == "bomber":
        body(g, "metal", lambda c, n: C["olive"] if n.z > -0.1 else C["olive_d"],
             [(-2.2, 0.15, 0.12, -0.05), (-1.6, 0.45, 0.34, 0.0), (-0.5, 0.66, 0.5, 0.0), (1.0, 0.6, 0.45, 0.02),
              (1.9, 0.3, 0.22, 0.1)], 10, 0.7)
        body(g, "gloss", C["black"], [(-1.75, 0.05, 0.05, 0.25), (-1.3, 0.28, 0.2, 0.36), (-0.8, 0.1, 0.08, 0.47)], 8, 1.0)
        wing(g, "metal", C["olive_d"], [(0.55, -0.6), (2.3, 0.0), (2.3, 0.75), (0.55, 0.85)], 0.0, 0.18)
        for s in (-1, 1):
            body_x = s * 1.45
            g.cyl("metal", C["grey"], (body_x, 0.3, -0.12), 0.34, 1.7, 12, r=rot(90, 0, 0))
            g.cyl("metal", C["graphite"], (body_x, -0.62, -0.12), 0.38, 0.2, 12, r=rot(90, 0, 0))
            g.cyl("matte", C["black"], (body_x, -0.73, -0.12), 0.27, 0.04, 12, r=rot(90, 0, 0))
            g.cyl("glow_amber", C["white"], (body_x, 1.18, -0.12), 0.23, 0.07, 12, r=rot(90, 0, 0))
            g.prism("metal", C["olive"], [(s * 0.3, 1.0, 0.3), (s * 1.0, 1.75, 0.95), (s * 1.0, 2.05, 0.95),
                                          (s * 0.3, 1.8, 0.3)], (0.1, 0, 0))
            g.cyl("metal", C["black"], (s * 0.75, -0.9, -0.35), 0.07, 1.2, 6, r=rot(90, 0, 0))
            g.box("matte", C["hazard"], (s * 1.9, 0.35, 0.1), (0.18, 0.55, 0.03))
        g.sphere("glow_red", C["white"], (0, 0.3, 0.55), 0.14)
    else:  # drone
        g.sphere("metal", C["red_d"], (0, 0, 0), 0.52, 2, vary=0.14)
        g.cyl("metal", C["graphite"], (0, 0, 0), 0.6, 0.16, 12)
        g.cyl("metal", C["black"], (0, -0.47, 0), 0.28, 0.14, 12, r=rot(90, 0, 0))
        g.sphere("glow_red", C["white"], (0, -0.52, 0), 0.19, 2)
        for i in range(4):
            a = math.pi / 4 + i * math.pi / 2
            x, z = math.cos(a), math.sin(a) * 0.55
            g.box("metal", C["graphite"], (x * 0.65, 0, z * 0.65), (0.6, 0.1, 0.08), r=(0, -math.atan2(z, x), 0))
            g.cyl("metal", C["grey"], (x, 0.05, z), 0.17, 0.6, 10, r=rot(90, 0, 0))
            g.cyl("glow_amber", C["white"], (x, 0.37, z), 0.11, 0.05, 10, r=rot(90, 0, 0))
        g.cyl("metal", C["steel"], (0, 0.1, 0.75), 0.03, 0.55, 4)
    return g.object("enemy_%s" % kind)


def build_boss_part(kind):
    g = Geo(7)
    if kind == "turret_pod":
        g.cyl("metal", C["graphite"], (0, 0, -0.2), 1.1, 0.8, 10, r2=0.95)
        g.sphere("metal", C["olive"], (0, 0, 0.2), 0.9, 2, scale=(1, 1.05, 0.75))
        for x in (-0.3, 0.3):
            g.cyl("metal", C["steel"], (x, -1.2, 0.3), 0.16, 1.6, 8, r=rot(90, 0, 0))
            g.cyl("metal", C["black"], (x, -1.98, 0.3), 0.2, 0.2, 8, r=rot(90, 0, 0))
        g.box("glow_red", C["white"], (0, -0.86, 0.45), (0.5, 0.06, 0.14))
    else:  # pylon
        g.box("metal", C["graphite"], (0, 0, -0.2), (1.6, 1.6, 2.2))
        for a in range(4):
            g.box("metal", C["grey"], (math.cos(a * math.pi / 2) * 0.85, math.sin(a * math.pi / 2) * 0.85, -0.2),
                  (0.3, 0.3, 2.5))
        g.cyl("metal", C["steel"], (0, 0, 1.4), 0.55, 1.0, 8, r2=0.35)
        for z in (1.2, 1.55):
            g.cyl("glow_cyan", C["white"], (0, 0, z), 0.62, 0.06, 12)
        g.sphere("glow_magenta", C["white"], (0, 0, 2.2), 0.42, 2)
    return g.object("boss_%s" % kind)


def build_boss(kind):
    g = Geo(9)
    if kind == "canyon_guardian":
        g.prism("metal", C["graphite"], [(-12, -3, 0), (-8, -6, 0), (8, -6, 0), (12, -3, 0), (12, 4, 0),
                                         (8, 6, 0), (-8, 6, 0), (-12, 4, 0)], (0, 0, 2.4))
        g.prism("metal", C["olive"], [(-9, -2.5, 1.5), (-6, -4.8, 1.5), (6, -4.8, 1.5), (9, -2.5, 1.5),
                                      (8, 4.2, 1.5), (-8, 4.2, 1.5)], (0, 0, 0.9))
        for i in range(12):
            for y in (-5.0, 5.0):
                g.box("metal", C["grey"], (-9.9 + i * 1.8, y, 1.35), (1.5, 1.4, 0.4), vary=0.2)
        g.cyl("metal", C["steel_d"], (0, 0, 1.95), 2.6, 0.7, 16)
        g.sphere("glow_cyan", C["white"], (0, 0, 2.5), 1.6, 2)
        for i in range(8):
            a = i * math.tau / 8
            g.box("metal", C["steel"], (math.cos(a) * 2.3, math.sin(a) * 2.3, 2.6), (0.5, 0.3, 1.0), r=(0, 0, a))
        for sx in (-1, 1):
            g.box("matte", C["hazard"], (sx * 11.2, 0, 1.25), (0.5, 6.0, 0.12))
            g.cyl("metal", C["graphite"], (sx * 10.5, 4.2, -0.6), 1.0, 3.2, 10, r=rot(90, 0, 0))
            g.cyl("glow_amber", C["white"], (sx * 10.5, 5.85, -0.6), 0.75, 0.12, 10, r=rot(90, 0, 0))
            for sy in (-1, 1):
                g.cyl("metal", C["steel_d"], (sx * 7, sy * 3.5, 1.7), 1.4, 0.9, 12)
        g.cyl("metal", C["steel"], (6, 4.5, 3.2), 0.2, 3, 6)
        g.sphere("metal", C["steel"], (6, 4.5, 4.7), 0.9, 2, scale=(1, 1, 0.4))
        for i in range(14):
            g.box("glow_cyan" if i % 2 else "glow_red", C["white"], (-6.5 + i, -6.05, 0.3), (0.55, 0.15, 0.3))
    else:  # leviathan_core
        g.prism("metal", C["graphite"], [(-9, -2, 0), (-5, -5, 0), (5, -5, 0), (9, -2, 0), (7, 5, 0), (-7, 5, 0)],
                (0, 0, 1.6))
        g.sphere("glow_violet", C["white"], (0, 0, 2.5), 2.6, 3)
        for i in range(10):
            a = i * math.tau / 10
            g.prism("metal", C["neon_wall2"], [(math.cos(a - 0.14) * 3.6, math.sin(a - 0.14) * 3.6, 0.8),
                                               (math.cos(a) * 3.0, math.sin(a) * 3.0, 4.4),
                                               (math.cos(a + 0.14) * 3.6, math.sin(a + 0.14) * 3.6, 0.8)],
                    (math.cos(a) * 0.5, math.sin(a) * 0.5, 0))
        for s in (-1, 1):
            g.box("metal", C["graphite"], (s * 8, 0, 1.2), (2.4, 8, 2.4), r=(0, math.radians(12 * s), 0))
            g.box("glow_magenta", C["white"], (s * 8, 0, 2.55), (1.6, 6, 0.2))
            g.cyl("metal", C["steel"], (s * 5, -3.6, 0.6), 0.55, 3.0, 10, r=rot(90, 0, 0))
            g.cyl("glow_magenta", C["white"], (s * 5, -5.15, 0.6), 0.38, 0.12, 10, r=rot(90, 0, 0))
            for y in (-2.5, 0.0, 2.5):
                g.box("glow_cyan", C["white"], (s * 9.25, y, 1.2), (0.12, 1.2, 0.3))
        g.cyl("metal", C["steel"], (0, 4, 1.6), 0.3, 3.5, 6)
        g.sphere("glow_violet", C["white"], (0, 4, 3.6), 0.8, 2)
    return g.object("boss_%s" % kind)


# ================================================================ pickups
def build_pickup(kind):
    g = Geo(11)
    if kind == "pickup_fuel":
        g.cyl("metal", C["buoy"], (0, 0, 0), 0.55, 1.15, 14)
        for z in (-0.42, 0.42):
            g.cyl("metal", C["graphite"], (0, 0, z), 0.59, 0.1, 14)
        g.cyl("metal", C["white"], (0, 0, 0), 0.565, 0.36, 14)
        g.box("matte", C["buoy"], (0, -0.57, 0), (0.14, 0.04, 0.24))
        g.cyl("metal", C["steel"], (0.22, 0, 0.66), 0.14, 0.16, 8)
        g.cyl("glow_amber", C["white"], (0, 0, 0.6), 0.45, 0.03, 14)
    else:
        g.cyl("glow_cyan", C["white"], (0, 0, 0), 0.3, 1.0, 12)
        for z in (-0.6, 0.6):
            g.cyl("metal", C["graphite"], (0, 0, z), 0.42, 0.26, 12)
            g.cyl("metal", C["steel"], (0, 0, z * 1.4), 0.18, 0.16, 8)
        for a in range(3):
            g.box("metal", C["white"], (math.cos(a * 2.09) * 0.37, math.sin(a * 2.09) * 0.37, 0),
                  (0.08, 0.08, 1.1))
    return g.object(kind)


# ================================================================ terrain
# Cross-section of one bank: (distance from river center, height as a fraction of
# the cliff height H, or absolute when marked "a"). Shore 13..18 m is flat.
BANK = [(0.0, -2.4, "a"), (8.5, -2.2, "a"), (10.6, -1.1, "a"), (11.7, -0.15, "a"), (12.7, 0.8, "a"),
        (13.6, SHORE_Y, "a"), (17.6, SHORE_Y, "a"), (18.8, 1.6, "a"), (19.5, 0.27, "h"), (21.3, 0.33, "h"),
        (21.9, 0.6, "h"), (23.8, 0.66, "h"), (24.4, 0.96, "h"), (26.0, 1.0, "h"), (29.0, 1.03, "h"),
        (33.0, 1.08, "h"), (38.0, 1.16, "h"), (45.0, 1.3, "h"), (53.0, 1.5, "h"), (64.0, 1.85, "h")]

BIOMES = {
    "jungle": dict(H=13.0, var=4.0, rough=1.5, block=0.0, peaks=0.0, falls=True,
                   bed="#2f6f62", wet="#4d5a3a", shore=("#c9b878", "#6f9e38"), top=("#3f8f30", "#5aa83a"),
                   strata=("#7d8078", "#656a66", "#8d8b7c", "#5b6055"), patch="#4d8a2f"),
    "desert": dict(H=16.0, var=5.0, rough=1.8, block=0.0, peaks=0.0, falls=True,
                   bed="#4f7a6a", wet="#9a5a34", shore=("#e8b45c", "#d99a48"), top=("#e0a050", "#c9783a"),
                   strata=("#c0552a", "#a33f22", "#d97838", "#8c3620", "#d68d4a"), patch="#d99a48"),
    "ice": dict(H=12.0, var=3.0, rough=2.0, block=0.0, peaks=11.0, falls=True,
                bed="#2f6b8f", wet="#7fa8c4", shore=("#eef5fd", "#dbe9f7"), top=("#f4f9ff", "#e2eefa"),
                strata=("#7b8798", "#95a7bd", "#6c7686", "#aac6de"), patch="#cfe4f6"),
    "industrial": dict(H=8.0, var=2.0, rough=0.4, block=1.6, peaks=0.0, falls=False,
                       bed="#263438", wet="#3a3f38", shore=("#77797a", "#686a6c"), top=("#585b57", "#6b6458"),
                       strata=("#76787a", "#66696d", "#85847e", "#5a5d62"), patch="#4a5236"),
    "neon": dict(H=15.0, var=5.0, rough=1.8, block=1.4, peaks=0.0, falls=True,
                 bed="#101235", wet="#2a2458", shore=("#564a86", "#463c70"), top=("#4d3f7c", "#5f4a90"),
                 strata=("#8a62b4", "#6a4f9c", "#a4689e", "#58508c"), patch="#2f6078"),
}


def pnoise(y, z, freq, seed):
    """Noise periodic in y with period CHUNK_LEN, so chunks tile seamlessly."""
    th = math.tau * y / CHUNK_LEN
    r = CHUNK_LEN * freq / math.tau
    return noise.noise(Vector((r * math.cos(th) + seed * 13.17, r * math.sin(th), z * freq + seed * 7.31)))


def bank_points(H):
    pts = [(x, v * H if kind == "h" else v) for x, v, kind in BANK]
    out = [pts[0]]
    for (x0, z0), (x1, z1) in zip(pts, pts[1:]):
        length = math.hypot(x1 - x0, z1 - z0)
        steps = max(1, int(length / (1.9 if x0 < 30 else 3.8))) if x0 >= 11.0 else 1
        for i in range(1, steps + 1):
            t = i / steps
            out.append((x0 + (x1 - x0) * t, z0 + (z1 - z0) * t))
    return out


def build_bank(g, cfg, side, variant, seed):
    """One side of the river. Returns the vertex grid [row][col]."""
    rows = 48
    base = bank_points(1.0)  # column layout is fixed; heights vary per row
    grid = []
    for j in range(rows + 1):
        y = -CHUNK_LEN / 2 + CHUNK_LEN * j / rows
        window = math.sin(math.pi * j / rows)  # 0 at the chunk edges
        sd = seed + (0 if side < 0 else 5)
        H = cfg["H"] + cfg["var"] * (pnoise(y, 0, 0.045, sd) * 1.6 + window * pnoise(y, 3, 0.09, sd + variant * 31))
        line = []
        for i, (x, zf) in enumerate(base):
            z = zf if x < 19.0 else None
            if z is None:
                z = _height_at(x, H)
            dx = dz = 0.0
            if x > 18.0:
                weight = min(1.0, (x - 18.0) / 1.6)
                n = (pnoise(y, z, 0.13, sd) * 1.3 + pnoise(y, z, 0.34, sd + 2) * 0.6
                     + window * pnoise(y, z, 0.2, sd + variant * 17) * 0.9)
                dx = n * cfg["rough"] * weight
                if cfg["block"]:
                    dx = round(dx / cfg["block"]) * cfg["block"]
                if x > 26.0:
                    dz = pnoise(y, x, 0.08, sd + 4) * 2.4 * min(1.0, (x - 26.0) / 6.0)
                if cfg["peaks"] and x > 30.0:
                    ridge = max(0.0, 1.0 - abs(pnoise(y, x * 2.0, 0.07, sd + 6)) * 2.6)
                    dz += ridge ** 1.5 * cfg["peaks"] * min(1.0, (x - 30.0) / 10.0)
            elif 9.0 < x < 13.0:
                dx = pnoise(y, 0, 0.22, sd + 8) * 1.1
            elif x >= 13.0:
                dz = pnoise(y, x, 0.25, sd + 9) * 0.12
            jy = g.rng.uniform(-0.45, 0.45) if 0 < j < rows and x > 11.0 else 0.0
            line.append(g.bm.verts.new((side * (x + dx), y + jy, z + dz)))
        grid.append(line)
    return grid


def _height_at(x, H):
    pts = [(bx, v * H if kind == "h" else v) for bx, v, kind in BANK]
    for (x0, z0), (x1, z1) in zip(pts, pts[1:]):
        if x0 <= x <= x1:
            return z0 + (z1 - z0) * (x - x0) / (x1 - x0)
    return pts[-1][1]


def build_waterfall(g, grid, side, row, mat_color):
    """Cascade ribbon that hugs the bank from the plateau down into the river."""
    cols = len(grid[0])
    start = next(i for i in range(cols) if abs(grid[row][i].co.x) >= 26.0 or i == cols - 1)
    end = next(i for i in range(cols) if abs(grid[row][i].co.x) >= 11.5)
    lift = Vector((-side * 0.45, 0, 0.3))
    dist = 0.0
    for i in range(start, end, -1):
        a0, a1 = grid[row - 1][i].co + lift, grid[row + 1][i].co + lift
        b0, b1 = grid[row - 1][i - 1].co + lift, grid[row + 1][i - 1].co + lift
        step = ((a0 + a1) * 0.5 - (b0 + b1) * 0.5).length
        pts = (a0, b0, b1, a1) if side > 0 else (a1, b1, b0, a0)
        uvs = ((0, dist), (0, dist + step), (1, dist + step), (1, dist))
        if side < 0:
            uvs = ((1, dist), (1, dist + step), (0, dist + step), (0, dist))
        g.face("waterfall", mat_color, pts, uvs, vary=0.0)
        dist += step
    for i in (start, end + 1, (start + end) // 2):
        p = (grid[row - 1][i].co + grid[row + 1][i].co) * 0.5 + lift
        for k in range(5):
            g.sphere("foam", C["white"], (p.x + g.rng.uniform(-0.7, 0.7), p.y + g.rng.uniform(-1.4, 1.4), p.z),
                     g.rng.uniform(0.25, 0.65), 1, scale=(1, 1, 0.45), rough=0.3, vary=0.02)


def sample_faces(g, faces, count):
    """Random points on faces, weighted by area."""
    if not faces or count <= 0:
        return []
    picks = g.rng.choices(faces, weights=[f.calc_area() for f in faces], k=count)
    out = []
    for f in picks:
        vs = [v.co for v in f.verts]
        a, b = g.rng.random(), g.rng.random()
        if a + b > 1.0:
            a, b = 1.0 - a, 1.0 - b
        out.append((vs[0] + (vs[1] - vs[0]) * a + (vs[2] - vs[0]) * b, f.normal.copy()))
    return out


def vine(g, p, n, color):
    out = Vector((n.x, n.y, 0)).normalized() * 0.3
    for k in range(g.rng.randint(3, 7)):
        c = p + out + Vector((0, g.rng.uniform(-0.3, 0.3), -k * 0.55))
        g.sphere("foliage", color, c, 0.48 - k * 0.04, 1, scale=(0.55, 1.0, 1.0), rough=0.35, vary=0.2)


def decorate(g, biome, cfg, faces, stream_ys):
    flat = [f for f in faces if f.normal.z > 0.72]
    plateau = [f for f in flat if 24.0 < abs(f.calc_center_median().x) < 44.0 and f.calc_center_median().z > 4.0]
    ledges = [f for f in flat if 19.0 < abs(f.calc_center_median().x) < 25.0 and f.calc_center_median().z > 2.5]
    shore = [f for f in flat if 13.0 < abs(f.calc_center_median().x) < 18.0]
    edge = [f for f in faces if 11.2 < abs(f.calc_center_median().x) < 13.2]
    steep = [f for f in faces if f.normal.z < 0.35 and 20.0 < abs(f.calc_center_median().x) < 27.0
             and f.calc_center_median().z > 5.0]

    def scatter(pool, count, fn, lo, hi, margin=2.4):
        for p, _ in sample_faces(g, pool, count):
            near_stream = any((p.x > 0) == (s > 0) and abs(p.y - y) < margin for s, y in stream_ys)
            if not near_stream:
                placed(g, p - Vector((0, 0, 0.1)), g.rng.uniform(lo, hi), fn)

    pebble_cols = (cfg["strata"][0], cfg["strata"][1])
    scatter(edge, 70, lambda g: g.sphere("matte", lin(g.rng.choice(pebble_cols)), (0, 0, 0), 0.45, 1,
                                         scale=(1.2, 1.0, 0.7), rough=0.3, vary=0.18), 0.5, 1.5, 1.6)
    if biome == "jungle":
        scatter(plateau, 46, lambda g: tree_jungle_a(g, 1), 0.9, 1.7)
        scatter(plateau, 22, lambda g: tree_jungle_b(g, 1), 0.9, 1.6)
        scatter(plateau, 8, palm_tree, 0.9, 1.4)
        scatter(ledges, 30, bush, 0.8, 1.6)
        scatter(shore, 16, lambda g: bush(g, True), 0.5, 0.9)
        scatter(shore, 70, lambda g: grass_tuft(g, C["leaf_lime"]), 0.7, 1.4)
        for p, n in sample_faces(g, steep, 34):
            vine(g, p, n, C["leaf_dark"] if g.rng.random() < 0.5 else C["leaf_a"])
    elif biome == "desert":
        scatter(plateau, 9, mesa_rock, 0.6, 1.5)
        scatter(plateau, 16, cactus, 0.8, 1.5)
        scatter(plateau, 28, rock_b, 0.6, 1.8)
        scatter(ledges, 22, lambda g: bush(g, False, C["shrub"]), 0.6, 1.3)
        scatter(shore, 14, desert_shrub, 0.7, 1.2)
        scatter(shore, 40, lambda g: grass_tuft(g, C["shrub"]), 0.6, 1.2)
    elif biome == "ice":
        scatter(plateau, 44, tree_pine, 0.8, 1.6)
        scatter(plateau, 10, ice_spike, 0.8, 1.8)
        scatter(ledges, 16, ice_rock, 0.6, 1.4)
        scatter(shore, 14, ice_rock, 0.3, 0.8)
        for p, n in sample_faces(g, steep, 60):  # icicles
            h = g.rng.uniform(0.8, 2.2)
            g.cyl("gloss", C["ice"], p + Vector((n.x * 0.25, n.y * 0.25, -h * 0.5)), 0.2, h, 5,
                  r=rot(180, 0, 0), r2=0.01, vary=0.12)
    elif biome == "industrial":
        scatter(plateau, 9, factory_block, 0.6, 1.0, 5.0)
        scatter(plateau, 12, lambda g: bush(g, False, C["shrub"]), 1.0, 2.0)
        scatter(plateau, 8, fuel_depot, 0.7, 1.0, 4.0)
        scatter(ledges, 14, lambda g: (g.box("matte", C["rust"], (0, 0, 0.45), (1.0, 2.0, 0.9)),
                                       g.box("metal", C["steel"], (0, 0, 1.0), (0.8, 1.4, 0.2))), 0.8, 1.3)
        scatter(shore, 24, lambda g: g.cyl("metal", C["rust"] if g.rng.random() < 0.6 else C["hazard"],
                                           (0, 0, 0.45), 0.34, 0.9, 10), 0.8, 1.1)
        for side in (-1, 1):  # quay wall details: pipes, lamps, buttresses
            g.cyl("metal", C["rust"], (side * 18.3, 0, 2.6), 0.32, CHUNK_LEN, 10, r=rot(90, 0, 0))
            for k in range(8):
                y = -35 + k * 10
                g.box("matte", C["concrete"], (side * 18.6, y, 3.4), (1.2, 1.1, 5.2))
                g.box("metal", C["graphite"], (side * 14.0, y + 4, 2.3), (0.14, 0.14, 2.8))
                g.box("glow_amber", C["white"], (side * 13.8, y + 4, 3.75), (0.55, 0.35, 0.16))
    else:  # neon
        accents = ("glow_magenta", "glow_cyan", "glow_violet")

        def tower(h_lo, h_hi):
            def fn(g):
                neon_tower(g, g.rng.uniform(2.2, 4.0), g.rng.uniform(2.2, 3.6), g.rng.uniform(h_lo, h_hi),
                           g.rng.choice(accents))
            return fn
        for side in (-1, 1):
            for k in range(7):
                y = -34 + k * 11.3 + g.rng.uniform(-2, 2)
                if any(s == side and abs(y - sy) < 3.5 for s, sy in stream_ys):
                    continue
                placed(g, (side * 19.3, y, 0.8), 1.0, tower(3.0, 9.0), 0.0)
                g.box(accents[k % 3], C["white"], (side * 12.9, y, 0.95), (0.15, 4.5, 0.1))
        for p, _ in sample_faces(g, plateau, 26):
            placed(g, p, 1.0, tower(3.0, 8.0), 0.0)
        for p, n in sample_faces(g, steep, 22):  # signs bolted to the cliffs
            mat = g.rng.choice(accents)
            c = p + Vector((-math.copysign(0.7, p.x), 0, 0))
            g.box("matte", C["neon_dark"], c, (0.25, 1.9, 3.4))
            for k in range(5):
                g.box(mat, C["white"], c + Vector((-math.copysign(0.16, p.x), g.rng.uniform(-0.4, 0.4), -1.3 + k * 0.65)),
                      (0.06, g.rng.uniform(0.5, 1.5), 0.18))


def build_terrain(biome, variant, seed=7):
    """Full chunk scenery (both banks + riverbed), 80 m long, tileable along Y."""
    cfg = BIOMES[biome]
    g = Geo(seed * 100 + variant * 11 + len(biome))
    strata = [lin(h) for h in cfg["strata"]]
    shore = [lin(h) for h in cfg["shore"]]
    top = [lin(h) for h in cfg["top"]]
    bed, wet, patch = lin(cfg["bed"]), lin(cfg["wet"]), lin(cfg["patch"])

    def color(c, n):
        ax = abs(c.x)
        mottled = noise.noise(Vector((c.x * 0.19, c.y * 0.19, c.z * 0.19 + 3.7)))
        if c.z < -0.45:
            return bed
        if c.z < 0.55:
            return wet
        if ax < 18.4:
            return shore[0] if mottled < 0.05 else shore[1]
        if n.z > 0.72:
            return top[0] if mottled < 0.0 else top[1]
        if n.z > 0.45 and mottled > 0.0:
            return patch
        col = strata[int((c.z + mottled * 2.4 + 20.0) / 1.7) % len(strata)]
        ao = 0.72 + 0.28 * min(1.0, max(0.0, (c.z - 1.0) / 6.0))
        return (col[0] * ao, col[1] * ao, col[2] * ao)

    terrain_faces = []
    streams = []
    grids = {}
    for side in (-1, 1):
        grid = build_bank(g, cfg, side, variant, seed)
        grids[side] = grid
        for j in range(len(grid) - 1):
            for i in range(len(grid[0]) - 1):
                a, b, c, d = grid[j][i], grid[j][i + 1], grid[j + 1][i + 1], grid[j + 1][i]
                quad = (a, b, c, d) if side > 0 else (a, d, c, b)
                split = ((0, 1, 2), (0, 2, 3)) if (i + j) % 2 else ((0, 1, 3), (1, 2, 3))
                for tri in split:
                    terrain_faces.append(g.bm.faces.new([quad[k] for k in tri]))
    g.paint(terrain_faces, "terrain", color, vary=0.09)
    if cfg["falls"]:
        for k, side in enumerate((-1, 1) if variant else (1,)):
            row = 14 + (variant * 9 + k * 13 + len(biome)) % 22
            tint = lin("#ff3fd0") if biome == "neon" else C["ice"] if biome == "ice" else lin("#9fe6f0")
            build_waterfall(g, grids[side], side, row, tint)
            streams.append((side, grids[side][row][-1].co.y))
    decorate(g, biome, cfg, terrain_faces, streams)
    return g.object("terrain_%s_%d" % (biome, variant))


# ================================================================ export
def export_glb(ob, path):
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    bpy.context.view_layer.objects.active = ob
    bpy.ops.export_scene.gltf(filepath=path, use_selection=True, export_format="GLB", export_apply=True,
                              export_yup=True, export_animations=False, export_cameras=False, export_lights=False)


def remove_object(ob):
    me = ob.data
    bpy.data.objects.remove(ob, do_unlink=True)
    bpy.data.meshes.remove(me)


def single(name, fn, seed):
    g = Geo(seed)
    fn(g)
    return g.object(name)


def main():
    os.makedirs(OUT_DIR, exist_ok=True)
    jobs = [("raptor_x", build_raptor_x)]
    for k in ("interceptor", "bomber", "drone"):
        jobs.append(("enemy_%s" % k, lambda k=k: build_enemy(k)))
    for k in ("canyon_guardian", "leviathan_core"):
        jobs.append(("boss_%s" % k, lambda k=k: build_boss(k)))
    for k in ("turret_pod", "pylon"):
        jobs.append(("boss_%s" % k, lambda k=k: build_boss_part(k)))
    props = (tree_jungle_a, tree_jungle_b, palm_tree, tree_pine, desert_shrub, cactus, bush, rock_a, rock_b,
             ice_rock, mesa_rock, ice_spike, crystal_neon, bridge_wood, bridge_stone, bridge_metal, tower_comms,
             watchtower, radar_dish, factory_block, neon_sign, fuel_depot, buoy)
    for i, fn in enumerate(props):
        jobs.append((fn.__name__, lambda fn=fn, i=i: single(fn.__name__, fn, i + 3)))
    for k in ("pickup_fuel", "pickup_energy"):
        jobs.append((k, lambda k=k: build_pickup(k)))
    for b in BIOMES:
        for v in (0, 1):
            jobs.append(("terrain_%s_%d" % (b, v), lambda b=b, v=v: build_terrain(b, v)))

    for name, fn in jobs:
        ob = fn()
        ob.data.calc_loop_triangles()
        tris = len(ob.data.loop_triangles)
        export_glb(ob, os.path.join(OUT_DIR, name + ".glb"))
        remove_object(ob)
        print("[asset] %s (%d tris)" % (name, tris))
    print("[done] %d assets exported to %s" % (len(jobs), OUT_DIR))


if __name__ == "__main__":
    main()
