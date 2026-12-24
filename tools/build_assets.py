# River Raiders 3D - Procedural low-poly asset builder.
# Run headless:  blender --background --python tools/build_assets.py
# Conventions: Blender space Z-up, model forward = -Y (glTF export maps it to -Z forward in Godot).
# 1 unit = 1 meter. Flat shaded low-poly, reusable PBR materials, emissive accents.
import math
import os
import random

import bpy
import bmesh
from mathutils import Matrix, Vector

HERE = os.path.dirname(os.path.abspath(__file__))
OUT_DIR = os.path.abspath(os.path.join(HERE, "..", "assets", "3d", "exported"))

MAT_CACHE = {}


# ---------------------------------------------------------------- materials
def mat(name, color, rough=0.7, metal=0.0, emit=None, emit_strength=0.0, alpha=1.0):
    if name in MAT_CACHE:
        return MAT_CACHE[name]
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    # Node names are UI-localized (PT-BR here); resolve by type instead.
    b = next((n for n in m.node_tree.nodes if n.bl_idname == "ShaderNodeBsdfPrincipled"), None)
    b.inputs["Base Color"].default_value = (*color, 1.0)
    b.inputs["Roughness"].default_value = rough
    b.inputs["Metallic"].default_value = metal
    if emit is not None and "Emission Color" in b.inputs:
        b.inputs["Emission Color"].default_value = (*emit, 1.0)
        b.inputs["Emission Strength"].default_value = emit_strength
    if alpha < 1.0:
        b.inputs["Alpha"].default_value = alpha
        try:
            m.blend_method = "BLEND"
        except Exception:
            pass
    MAT_CACHE[name] = m
    return m


PALETTE = {
    "orange": (0.95, 0.42, 0.08),
    "white": (0.92, 0.94, 0.96),
    "graphite": (0.16, 0.17, 0.2),
    "steel": (0.45, 0.48, 0.52),
    "canopy": (0.1, 0.5, 0.6),
    "glow_cyan": (0.1, 0.9, 1.0),
    "glow_magenta": (1.0, 0.15, 0.8),
    "glow_red": (1.0, 0.1, 0.1),
    "glow_green": (0.2, 1.0, 0.3),
    "glow_violet": (0.55, 0.2, 1.0),
    "enemy_red": (0.75, 0.12, 0.12),
    "enemy_olive": (0.35, 0.4, 0.22),
    "enemy_grey": (0.3, 0.32, 0.35),
    "jungle_a": (0.13, 0.55, 0.2),
    "jungle_b": (0.25, 0.65, 0.25),
    "jungle_dark": (0.07, 0.35, 0.16),
    "trunk": (0.35, 0.22, 0.12),
    "palm": (0.2, 0.6, 0.3),
    "pine": (0.08, 0.3, 0.22),
    "sand": (0.85, 0.62, 0.3),
    "rock_grey": (0.5, 0.5, 0.52),
    "rock_red": (0.7, 0.32, 0.15),
    "ice": (0.8, 0.9, 1.0),
    "ice_blue": (0.35, 0.65, 0.9),
    "wood": (0.45, 0.3, 0.16),
    "metal": (0.55, 0.57, 0.6),
    "neon_panel": (0.05, 0.05, 0.1),
}


def std_mats():
    """Standard reusable material set used by most builders."""
    return {
        "orange": mat("rr_orange", PALETTE["orange"], 0.5, 0.2),
        "white": mat("rr_white", PALETTE["white"], 0.5, 0.1),
        "graphite": mat("rr_graphite", PALETTE["graphite"], 0.6, 0.4),
        "steel": mat("rr_steel", PALETTE["steel"], 0.4, 0.8),
        "cyan": mat("rr_glow_cyan", (0.05, 0.3, 0.35), 0.4, 0.0, PALETTE["glow_cyan"], 6.0),
        "magenta": mat("rr_glow_magenta", (0.3, 0.05, 0.25), 0.4, 0.0, PALETTE["glow_magenta"], 6.0),
    }


# ---------------------------------------------------------------- bmesh helpers
def _apply(bm, verts, m):
    bmesh.ops.transform(bm, matrix=m, verts=verts)


def _tr(loc, rot=None, scale=None):
    m = Matrix.Translation(Vector(loc))
    if rot:
        m = m @ Matrix.Rotation(rot[0], 4, "X") @ Matrix.Rotation(rot[1], 4, "Y") @ Matrix.Rotation(rot[2], 4, "Z")
    if scale:
        m = m @ Matrix.Diagonal(Vector((scale[0], scale[1], scale[2], 1.0)))
    return m


class Geo:
    """Accumulates primitives into one bmesh with per-primitive material index."""

    def __init__(self):
        self.bm = bmesh.new()
        self.mats = []
        self._names = {}

    def _mi(self, m):
        if m.name not in self._names:
            self._names[m.name] = len(self.mats)
            self.mats.append(m)
        return self._names[m.name]

    def _paint(self, verts, mi):
        # create_* ops return only verts; faces are recovered via vertex links.
        seen = set()
        for v in verts:
            for f in v.link_faces:
                if f.index not in seen:
                    seen.add(f.index)
                    f.material_index = mi

    def box(self, m, loc, size, rot=None):
        r = bmesh.ops.create_cube(self.bm, size=1.0)
        _apply(self.bm, r["verts"], _tr(loc, rot, size))
        self._paint(r["verts"], self._mi(m))

    def cyl(self, m, loc, radius, depth, seg=8, rot=None, r2=None):
        r = bmesh.ops.create_cone(
            self.bm, cap_ends=True, cap_tris=False, segments=seg,
            radius1=radius, radius2=radius if r2 is None else r2, depth=depth,
        )
        _apply(self.bm, r["verts"], _tr(loc, rot))
        self._paint(r["verts"], self._mi(m))

    def sphere(self, m, loc, radius, sub=1, scale=None):
        r = bmesh.ops.create_icosphere(self.bm, subdivisions=sub, radius=radius)
        mm = _tr(loc)
        if scale:
            mm = mm @ Matrix.Diagonal(Vector((scale[0], scale[1], scale[2], 1.0)))
        _apply(self.bm, r["verts"], mm)
        self._paint(r["verts"], self._mi(m))

    def cone(self, m, loc, radius, depth, seg=8, rot=None, r2=0.0):
        r = bmesh.ops.create_cone(
            self.bm, cap_ends=True, cap_tris=False, segments=seg,
            radius1=radius, radius2=r2, depth=depth,
        )
        _apply(self.bm, r["verts"], _tr(loc, rot))
        self._paint(r["verts"], self._mi(m))

    def jitter(self, amount, seed=0):
        rng = random.Random(seed)
        for v in self.bm.verts:
            v.co += Vector((rng.uniform(-amount, amount) for _ in range(3)))

    def object(self, name):
        self._names = getattr(self, "_names", None) or {}
        bmesh.ops.recalc_face_normals(self.bm, faces=self.bm.faces)
        me = bpy.data.meshes.new(name)
        self.bm.to_mesh(me)
        self.bm.free()
        for p in me.polygons:
            p.use_smooth = False
        for m in self.mats:
            me.materials.append(m)
        ob = bpy.data.objects.new(name, me)
        bpy.context.scene.collection.objects.link(ob)
        return ob


# ---------------------------------------------------------------- models
def build_raptor_x():
    g = Geo()
    M = std_mats()
    orange, white, graphite, steel, cyan = M["orange"], M["white"], M["graphite"], M["steel"], M["cyan"]
    # fuselage (nose at -Y)
    g.box(orange, (0, -0.2, 0), (1.1, 3.4, 0.55))
    g.box(white, (0, 0.9, 0.05), (0.9, 1.6, 0.6))
    g.cone(orange, (0, -2.3, 0), 0.55, 1.4, 4, rot=(math.radians(90), 0, 0), r2=0.05)
    # canopy
    g.sphere(mat("rr_canopy", PALETTE["canopy"], 0.15, 0.0, PALETTE["glow_cyan"], 1.2, 0.45),
             (0, -0.9, 0.35), 0.5, 1, scale=(0.8, 1.5, 0.7))
    # wings (swept)
    for s in (-1, 1):
        g.box(orange, (s * 1.6, 0.35, -0.05), (2.4, 1.5, 0.14), rot=(0, 0, math.radians(-14 * s)))
        g.box(white, (s * 2.6, 0.55, -0.02), (0.7, 0.9, 0.16), rot=(0, 0, math.radians(-14 * s)))
        g.box(graphite, (s * 0.85, 1.1, 0.1), (0.35, 1.6, 0.5))  # intakes
        # engines
        g.cyl(steel, (s * 0.85, 1.7, 0.0), 0.32, 1.5, 8, rot=(math.radians(90), 0, 0))
        g.cyl(cyan, (s * 0.85, 2.5, 0.0), 0.24, 0.12, 8, rot=(math.radians(90), 0, 0))
        # nav lights
        g.sphere(mat("rr_nav_%s" % ("r" if s < 0 else "g"), (0.5, 0, 0), 0.4, 0.0,
                     PALETTE["glow_red"] if s < 0 else PALETTE["glow_green"], 8.0),
                 (s * 2.95, 0.3, 0.0), 0.09)
        # tail fins
        g.box(graphite, (s * 0.55, 1.9, 0.45), (0.12, 0.9, 0.8), rot=(0, math.radians(20 * s), 0))
    # tail boom + vents
    g.box(graphite, (0, 2.2, 0.1), (0.7, 0.8, 0.4))
    g.box(cyan, (0, 2.2, 0.32), (0.4, 0.5, 0.06))
    return g.object("raptor_x")


def build_enemy(kind):
    g = Geo()
    graphite = mat("rr_graphite", PALETTE["graphite"], 0.6, 0.4)
    steel = mat("rr_steel", PALETTE["steel"], 0.4, 0.8)
    cyan = mat("rr_glow_cyan", (0.05, 0.3, 0.35), 0.4, 0.0, PALETTE["glow_cyan"], 6.0)
    magenta = mat("rr_glow_magenta", (0.3, 0.05, 0.25), 0.4, 0.0, PALETTE["glow_magenta"], 6.0)
    if kind == "interceptor":
        red = mat("rr_enemy_red", PALETTE["enemy_red"], 0.5, 0.3)
        g.box(red, (0, 0, 0), (0.5, 2.0, 0.4))
        g.cone(red, (0, -1.3, 0), 0.25, 0.8, 4, rot=(math.radians(90), 0, 0))
        for s in (-1, 1):
            g.box(graphite, (s * 0.8, 0.3, 0), (1.2, 0.8, 0.08), rot=(0, 0, math.radians(-20 * s)))
        g.cyl(magenta, (0, 1.05, 0), 0.16, 0.1, 8, rot=(math.radians(90), 0, 0))
    elif kind == "bomber":
        olive = mat("rr_enemy_olive", PALETTE["enemy_olive"], 0.7, 0.2)
        g.box(olive, (0, 0, 0), (1.2, 2.8, 0.8))
        g.box(olive, (0, -1.6, 0), (0.7, 0.8, 0.5))
        g.box(graphite, (0, 0.4, 0.1), (3.6, 1.0, 0.15))
        for s in (-1, 1):
            for yy in (-0.2, 0.6):
                g.cyl(steel, (s * 1.4, yy + 0.2, -0.1), 0.22, 0.9, 8, rot=(math.radians(90), 0, 0))
                g.cyl(magenta, (s * 1.4, yy + 0.68, -0.1), 0.14, 0.08, 8, rot=(math.radians(90), 0, 0))
        g.box(steel, (0, 1.2, 0.5), (0.5, 0.6, 0.4))
    else:  # drone
        grey = mat("rr_enemy_grey", PALETTE["enemy_grey"], 0.5, 0.5)
        g.sphere(grey, (0, 0, 0), 0.45, 1)
        g.sphere(magenta, (0, -0.35, 0), 0.18, 1)
        for i in range(6):
            a = i * math.tau / 6
            g.box(graphite, (math.cos(a) * 0.75, math.sin(a) * 0.75, 0), (0.35, 0.12, 0.06),
                  rot=(0, 0, a))
        g.cyl(cyan, (0, 0, 0.45), 0.1, 0.1, 6)
    return g.object("enemy_%s" % kind)


def build_boss_part(kind):
    g = Geo()
    graphite = mat("rr_graphite", PALETTE["graphite"], 0.6, 0.4)
    steel = mat("rr_steel", PALETTE["steel"], 0.4, 0.8)
    if kind == "turret_pod":
        g.cyl(graphite, (0, 0, 0), 1.0, 1.2, 8)
        g.cyl(steel, (0, -1.1, 0.2), 0.28, 1.6, 6, rot=(math.radians(90), 0, 0))
        g.box(steel, (0, 0.4, 0.8), (1.4, 1.0, 0.5))
    else:  # pylon
        g.box(graphite, (0, 0, 0), (1.6, 1.6, 2.6))
        g.cyl(steel, (0, 0, 1.6), 0.5, 1.0, 6)
        g.sphere(mat("rr_glow_magenta", (0.3, 0.05, 0.25), 0.4, 0.0, PALETTE["glow_magenta"], 6.0),
                 (0, 0, 2.2), 0.4, 1)
    return g.object("boss_%s" % kind)


def build_boss(kind):
    g = Geo()
    graphite = mat("rr_graphite", PALETTE["graphite"], 0.6, 0.4)
    steel = mat("rr_steel", PALETTE["steel"], 0.4, 0.8)
    if kind == "canyon_guardian":
        orange = mat("rr_orange", PALETTE["orange"], 0.5, 0.2)
        cyan = mat("rr_glow_cyan", (0.05, 0.3, 0.35), 0.4, 0.0, PALETTE["glow_cyan"], 6.0)
        g.box(graphite, (0, 0, 0), (22, 12, 2.4))
        g.box(orange, (0, 0, 1.4), (16, 9, 1.2))
        g.box(steel, (0, -5, 0.4), (24, 2, 1.6))
        g.box(steel, (0, 5, 0.4), (24, 2, 1.6))
        g.sphere(cyan, (0, 0, 2.4), 1.6, 2)  # core
        for sx in (-1, 1):
            for sy in (-1, 1):
                g.cyl(graphite, (sx * 7, sy * 3.5, 1.8), 1.1, 1.6, 8)
                g.cyl(steel, (sx * 7, sy * 3.5 - 1.2, 1.8), 0.3, 1.6, 6, rot=(math.radians(90), 0, 0))
        g.cyl(steel, (6, 4.5, 2.6), 0.2, 3, 6)
        g.sphere(steel, (6, 4.5, 4.2), 0.9, 1, scale=(1, 1, 0.4))
        g.box(cyan, (0, -6.1, 0.6), (10, 0.2, 0.5))
    else:  # leviathan_core
        violet = mat("rr_glow_violet", (0.2, 0.05, 0.35), 0.4, 0.0, PALETTE["glow_violet"], 8.0)
        magenta = mat("rr_glow_magenta", (0.3, 0.05, 0.25), 0.4, 0.0, PALETTE["glow_magenta"], 6.0)
        g.sphere(violet, (0, 0, 2.5), 2.6, 2)
        g.box(graphite, (0, 0, 0), (18, 10, 1.6))
        for s in (-1, 1):
            g.box(graphite, (s * 8, 0, 1.2), (2.4, 8, 2.4), rot=(0, math.radians(12 * s), 0))
            g.box(magenta, (s * 8, 0, 2.5), (1.6, 6, 0.3))
            g.cyl(steel, (s * 5, -3, 0.6), 0.5, 2.4, 8, rot=(math.radians(90), 0, 0))
            g.cyl(magenta, (s * 5, -4.2, 0.6), 0.35, 0.15, 8, rot=(math.radians(90), 0, 0))
        g.cyl(steel, (0, 4, 1.6), 0.3, 3.5, 6)
        g.sphere(violet, (0, 4, 3.4), 1.0, 1)
    return g.object("boss_%s" % kind)


def build_nature(kind, seed=1):
    rng = random.Random(seed)
    g = Geo()
    trunk = mat("rr_trunk", PALETTE["trunk"], 0.9)
    if kind == "tree_jungle_a":
        leaf = mat("rr_jungle_a", PALETTE["jungle_a"], 0.9)
        g.cyl(trunk, (0, 0, 1.2), 0.28, 2.4, 6)
        g.sphere(leaf, (0, 0, 3.0), 1.6, 1, scale=(1.2, 1.2, 0.8))
        g.sphere(leaf, (0.9, 0.4, 2.5), 1.0, 1)
    elif kind == "tree_jungle_b":
        leaf = mat("rr_jungle_b", PALETTE["jungle_b"], 0.9)
        dark = mat("rr_jungle_dark", PALETTE["jungle_dark"], 0.9)
        g.cyl(trunk, (0, 0, 1.8), 0.22, 3.6, 6)
        g.sphere(leaf, (0, 0, 4.0), 1.4, 1, scale=(1.0, 1.0, 1.2))
        g.sphere(dark, (-0.8, -0.5, 3.2), 0.9, 1)
    elif kind == "palm_tree":
        palm = mat("rr_palm", PALETTE["palm"], 0.9)
        for i in range(4):
            g.cyl(trunk, (i * 0.12, 0, 0.8 + i * 0.9), 0.16 - i * 0.02, 1.0, 5,
                  rot=(0, math.radians(6), 0))
        for i in range(6):
            a = i * math.tau / 6
            g.box(palm, (0.5 + math.cos(a) * 1.0, math.sin(a) * 1.0, 4.1), (1.9, 0.42, 0.08),
                  rot=(0, math.radians(-18), a))
    elif kind == "tree_pine":
        pine = mat("rr_pine", PALETTE["pine"], 0.9)
        g.cyl(trunk, (0, 0, 0.7), 0.18, 1.4, 6)
        g.cone(pine, (0, 0, 2.0), 1.2, 1.8, 7)
        g.cone(pine, (0, 0, 3.1), 0.9, 1.5, 7)
        g.cone(pine, (0, 0, 4.1), 0.6, 1.2, 7)
    elif kind == "desert_shrub":
        sand = mat("rr_sand", PALETTE["sand"], 0.95)
        g.sphere(mat("rr_shrub", (0.45, 0.5, 0.2), 0.95), (0, 0, 0.4), 0.7, 1, scale=(1.2, 1.2, 0.6))
        g.sphere(sand, (0.9, 0.5, 0.25), 0.45, 1, scale=(1.3, 1.1, 0.5))
    elif kind in ("rock_a", "rock_b", "ice_rock"):
        if kind == "ice_rock":
            m = mat("rr_ice", PALETTE["ice_blue"], 0.25, 0.0)
        elif kind == "rock_b":
            m = mat("rr_rock_red", PALETTE["rock_red"], 0.9)
        else:
            m = mat("rr_rock_grey", PALETTE["rock_grey"], 0.9)
        g.sphere(m, (0, 0, 0.6), 1.0, 1)
        g.jitter(0.35, seed)
    elif kind == "mesa_rock":
        m = mat("rr_rock_red", PALETTE["rock_red"], 0.9)
        g.cyl(m, (0, 0, 2.0), 2.6, 4.0, 9, r2=2.0)
        g.cyl(m, (0, 0, 4.1), 2.1, 0.4, 9)
        g.jitter(0.18, seed)
    elif kind == "ice_spike":
        m = mat("rr_ice_spike", PALETTE["ice"], 0.3)
        g.cone(m, (0, 0, 2.2), 1.1, 4.4, 5)
        g.cone(m, (0.9, 0.4, 1.2), 0.6, 2.4, 5)
    elif kind == "crystal_neon":
        m = mat("rr_crystal", (0.05, 0.3, 0.35), 0.2, 0.0, PALETTE["glow_cyan"], 5.0)
        g.cone(m, (0, 0, 1.6), 0.5, 3.2, 5)
        g.cone(m, (0.6, 0.3, 0.9), 0.3, 1.8, 5)
    else:
        raise ValueError(kind)
    return g.object(kind)


def build_structure(kind):
    g = Geo()
    steel = mat("rr_steel", PALETTE["steel"], 0.4, 0.8)
    graphite = mat("rr_graphite", PALETTE["graphite"], 0.6, 0.4)
    wood = mat("rr_wood", PALETTE["wood"], 0.9)
    if kind == "bridge_wood":
        g.box(wood, (0, 0, 0), (30, 4, 0.5))
        for s in (-1, 1):
            g.box(wood, (0, s * 2, 0.6), (30, 0.3, 0.8))
            for i in range(7):
                g.box(wood, (-13 + i * 4.4, s * 2, 0.3), (0.3, 0.3, 1.0))
        for xx in (-12, 0, 12):
            g.cyl(wood, (xx, 0, -1.6), 0.5, 3.2, 6)
    elif kind == "bridge_metal":
        g.box(steel, (0, 0, 0), (30, 5, 0.4))
        g.box(steel, (0, 0, 2.2), (30, 5, 0.4))
        for i in range(10):
            xx = -13.5 + i * 3
            g.box(graphite, (xx, 0, 1.1), (0.3, 5, 0.3), rot=(0, math.radians(35 if i % 2 else -35), 0))
        for xx in (-13, 13):
            g.box(steel, (xx, 0, 0.8), (0.8, 5.4, 2.4))
    elif kind == "tower_comms":
        for sx in (-1, 1):
            for sz in (-1, 1):
                g.box(steel, (sx * 1.0, sz * 1.0, 3), (0.25, 0.25, 6), rot=(math.radians(4 * sz), math.radians(-4 * sx), 0))
        for z in (1.5, 3.0, 4.5):
            g.box(steel, (0, 0, z), (2.4 - z * 0.2, 2.4 - z * 0.2, 0.18))
        g.cyl(steel, (0, 0, 6.6), 0.08, 1.6, 4)
        g.sphere(mat("rr_glow_red", (0.5, 0, 0), 0.4, 0, PALETTE["glow_red"], 8.0), (0, 0, 7.5), 0.14)
    elif kind == "radar_dish":
        g.box(graphite, (0, 0, 0.6), (1.6, 1.6, 1.2))
        g.cyl(steel, (0, 0, 1.6), 0.2, 1.2, 6)
        g.sphere(steel, (0, 0, 2.4), 1.3, 1, scale=(1, 1, 0.35))
    elif kind == "factory_block":
        g.box(graphite, (0, 0, 2), (8, 6, 4))
        g.box(steel, (0, 0, 4.2), (6, 5, 0.6))
        g.cyl(steel, (2.5, 1.5, 5.2), 0.5, 2.6, 8)
        g.cyl(steel, (-2.5, -1.5, 5.6), 0.5, 3.4, 8)
        win = mat("rr_glow_cyan", (0.05, 0.3, 0.35), 0.4, 0.0, PALETTE["glow_cyan"], 5.0)
        g.box(win, (0, -3.05, 2.2), (6, 0.1, 0.8))
        g.box(win, (0, 3.05, 2.2), (6, 0.1, 0.8))
    elif kind == "neon_sign":
        g.box(graphite, (0, 0, 2), (0.4, 0.4, 4))
        panel = mat("rr_neon_panel", PALETTE["neon_panel"], 0.5)
        g.box(panel, (0, 0, 4.4), (4.5, 0.4, 3))
        mag = mat("rr_glow_magenta", (0.3, 0.05, 0.25), 0.4, 0.0, PALETTE["glow_magenta"], 7.0)
        g.box(mag, (0, -0.25, 4.4), (3.6, 0.1, 2.2))
    elif kind == "fuel_depot":
        g.box(graphite, (0, 0, 0.4), (6, 4, 0.8))
        orange = mat("rr_orange", PALETTE["orange"], 0.5, 0.2)
        g.box(orange, (0, 0, 2.6), (6.4, 4.4, 0.3))
        for sx in (-1, 1):
            g.box(steel, (sx * 2.6, 0, 1.6), (0.3, 0.3, 2.0))
        g.box(mat("rr_glow_cyan", (0.05, 0.3, 0.35), 0.4, 0.0, PALETTE["glow_cyan"], 6.0), (0, -2.2, 2.2), (4, 0.1, 0.6))
        g.cyl(orange, (1.5, 1, 1.2), 0.6, 1.6, 8)
    elif kind == "buoy":
        red = mat("rr_buoy_red", (0.8, 0.15, 0.1), 0.6)
        white = mat("rr_white", PALETTE["white"], 0.5, 0.1)
        g.cone(red, (0, 0, 0.5), 0.5, 1.0, 8, r2=0.2)
        g.cyl(white, (0, 0, 1.2), 0.2, 0.5, 8)
        g.sphere(mat("rr_glow_red", (0.5, 0, 0), 0.4, 0, PALETTE["glow_red"], 8.0), (0, 0, 1.6), 0.12)
    else:
        raise ValueError(kind)
    return g.object(kind)


def build_pickup(kind):
    g = Geo()
    if kind == "pickup_fuel":
        red = mat("rr_buoy_red", (0.8, 0.15, 0.1), 0.5)
        white = mat("rr_white", PALETTE["white"], 0.5, 0.1)
        g.cyl(red, (0, 0, 0), 0.55, 1.1, 10)
        g.cyl(white, (0, 0, 0), 0.57, 0.3, 10)
        g.cyl(white, (0, 0, 0.62), 0.3, 0.15, 10)
    else:
        cyan = mat("rr_glow_cyan", (0.05, 0.3, 0.35), 0.4, 0.0, PALETTE["glow_cyan"], 7.0)
        graphite = mat("rr_graphite", PALETTE["graphite"], 0.6, 0.4)
        g.cyl(cyan, (0, 0, 0), 0.3, 0.9, 8)
        g.sphere(cyan, (0, 0, 0.45), 0.3, 1)
        g.sphere(cyan, (0, 0, -0.45), 0.3, 1)
        g.cyl(graphite, (0, 0, 0.75), 0.18, 0.2, 8)
        g.cyl(graphite, (0, 0, -0.75), 0.18, 0.2, 8)
    return g.object(kind)


# ---------------------------------------------------------------- terrain banks
def build_terrain(biome, seed=7):
    """One-sided bank strip: riverbed |x|<10, bank top ~2.4, hills beyond x=34."""
    rng = random.Random(seed)
    ph = [rng.uniform(0, math.tau) for _ in range(4)]
    g = Geo()
    if biome == "jungle":
        m = mat("rr_terrain_jungle", (0.16, 0.42, 0.18), 0.95)
    elif biome == "desert":
        m = mat("rr_terrain_desert", PALETTE["sand"], 0.95)
    elif biome == "ice":
        m = mat("rr_terrain_ice", (0.85, 0.9, 0.97), 0.8)
    elif biome == "industrial":
        m = mat("rr_terrain_industrial", (0.35, 0.36, 0.38), 0.9)
    else:
        m = mat("rr_terrain_neon", (0.12, 0.1, 0.2), 0.8)

    nx, nz = 40, 26
    sx, sz = 120.0, 80.0
    verts = []
    for iz in range(nz + 1):
        for ix in range(nx + 1):
            x = -sx / 2 + sx * ix / nx
            z = -sz / 2 + sz * iz / nz
            ax = abs(x)
            if ax < 9.5:
                h = -1.8
            elif ax < 13.0:
                t = (ax - 9.5) / 3.5
                h = -1.8 + t * t * (2.4 + 1.8)
            else:
                h = 2.4
                if ax > 30:
                    h += (ax - 30) * 0.22
                h += 0.5 * math.sin(z * 0.35 + ph[0]) * math.sin(x * 0.22 + ph[1])
                h += 0.25 * math.sin(z * 0.9 + x * 0.7 + ph[2])
            verts.append((x, h, z))
    faces = []
    idx = lambda ix, iz: iz * (nx + 1) + ix
    for iz in range(nz):
        for ix in range(nx):
            a, b, c, d = idx(ix, iz), idx(ix + 1, iz), idx(ix + 1, iz + 1), idx(ix, iz + 1)
            faces.append((a, b, c))
            faces.append((a, c, d))
    bm = g.bm
    vv = [bm.verts.new(p) for p in verts]
    for f in faces:
        face = bm.faces.new((vv[f[0]], vv[f[1]], vv[f[2]]))
        face.material_index = g._mi(m)
    g.jitter(0.06, seed)
    return g.object("terrain_%s" % biome)


# ---------------------------------------------------------------- export
def export_glb(ob, path):
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    bpy.context.view_layer.objects.active = ob
    base = dict(filepath=path, use_selection=True, export_format="GLB", export_apply=True)
    full = dict(base, export_yup=True, export_animations=False, export_cameras=False, export_lights=False)
    try:
        bpy.ops.export_scene.gltf(**full)
    except TypeError:
        bpy.ops.export_scene.gltf(**base)


def remove_object(ob):
    me = ob.data
    bpy.data.objects.remove(ob, do_unlink=True)
    bpy.data.meshes.remove(me)


def main():
    os.makedirs(OUT_DIR, exist_ok=True)
    jobs = [("raptor_x", lambda: build_raptor_x())]
    for k in ("interceptor", "bomber", "drone"):
        jobs.append(("enemy_%s" % k, lambda k=k: build_enemy(k)))
    for k in ("canyon_guardian", "leviathan_core"):
        jobs.append(("boss_%s" % k, lambda k=k: build_boss(k)))
    for k in ("turret_pod", "pylon"):
        jobs.append(("boss_%s" % k, lambda k=k: build_boss_part(k)))
    for i, k in enumerate(("tree_jungle_a", "tree_jungle_b", "palm_tree", "tree_pine",
                           "desert_shrub", "rock_a", "rock_b", "ice_rock", "mesa_rock",
                           "ice_spike", "crystal_neon")):
        jobs.append((k, lambda k=k, i=i: build_nature(k, seed=i + 3)))
    for k in ("bridge_wood", "bridge_metal", "tower_comms", "radar_dish",
              "factory_block", "neon_sign", "fuel_depot", "buoy"):
        jobs.append((k, lambda k=k: build_structure(k)))
    for k in ("pickup_fuel", "pickup_energy"):
        jobs.append((k, lambda k=k: build_pickup(k)))
    for b in ("jungle", "desert", "ice", "industrial", "neon"):
        jobs.append(("terrain_%s" % b, lambda b=b: build_terrain(b)))

    made = 0
    for name, fn in jobs:
        ob = fn()
        path = os.path.join(OUT_DIR, name + ".glb")
        export_glb(ob, path)
        remove_object(ob)
        made += 1
        print("[asset] %s -> %s" % (name, os.path.basename(path)))
    # purge orphan materials for a clean .blend-free run
    for m in list(bpy.data.materials):
        if m.users == 0:
            bpy.data.materials.remove(m)
    print("[done] %d assets exported to %s" % (made, OUT_DIR))


if __name__ == "__main__":
    main()