"""Shapes the cow: round forms that melt into each other, like clay, turned into one skin.

pip install scikit-image trimesh fast-simplification
python3 tools/make_art/make_cow.py obstacles/models

Faces -Z and stands at 0, in metres. The vertex colors aren't colors. They tell
obstacles/looks/cow_hide.gdshader what is where: red is bare pink skin, green is horn and hoof,
blue is the dark of eyes and nostrils.
"""
import sys

import fast_simplification
import numpy as np
import trimesh
from skimage.measure import marching_cubes

GRID = 0.011


def ball(at, size):
    at, size = np.array(at), np.array(size)

    def far(p):
        q = (p - at) / size
        length = np.linalg.norm(q, axis=-1)
        return (length - 1.0) * size.min() * np.clip(length, 0.6, 1.0)
    return far


def limb(*points):
    """A bent tube. Each point is x, y, z, radius."""
    points = np.array(points, float)

    def far(p):
        best = np.full(p.shape[:-1], 9.0)
        for a, b in zip(points[:-1], points[1:]):
            along = b[:3] - a[:3]
            share = np.clip((p - a[:3]) @ along / (along @ along), 0, 1)
            near = np.linalg.norm(p - a[:3] - share[..., None] * along, axis=-1)
            best = np.minimum(best, near - (a[3] + share * (b[3] - a[3])))
        return best
    return far


def both(make, at, *rest):
    """The same on the left and the right."""
    left = make((-at[0],) + tuple(at[1:]), *rest)
    right = make(at, *rest)
    return lambda p: np.minimum(left(p), right(p))


def both_limbs(*points):
    left = limb(*[(-p[0],) + tuple(p[1:]) for p in points])
    right = limb(*points)
    return lambda p: np.minimum(left(p), right(p))


def melt(a, b, soft):
    h = np.clip(0.5 + 0.5 * (b - a) / soft, 0, 1)
    return b + (a - b) * h - soft * h * (1 - h)


# Each is a shape, how softly it melts into the rest, and what it is made of.
BODY = [
    (ball((0, 0.97, 0.05), (0.335, 0.36, 0.66)), 0.01, ""),
    (ball((0, 0.90, 0.16), (0.345, 0.32, 0.46)), 0.08, ""),
    (ball((0, 1.03, -0.47), (0.245, 0.33, 0.28)), 0.10, ""),
    (ball((0, 1.07, 0.60), (0.27, 0.26, 0.27)), 0.10, ""),
    (limb((0, 1.27, -0.45, 0.07), (0, 1.25, 0.1, 0.06), (0, 1.27, 0.72, 0.055)), 0.10, ""),
    (both(ball, (0.19, 1.24, 0.46), (0.06, 0.05, 0.09)), 0.09, ""),
    (both(ball, (0.17, 1.02, -0.5), (0.12, 0.25, 0.15)), 0.08, ""),
    (both(ball, (0.18, 0.98, 0.66), (0.12, 0.24, 0.18)), 0.09, ""),
    (ball((0, 0.80, -0.62), (0.11, 0.17, 0.17)), 0.10, ""),
    (limb((0, 1.10, -0.60, 0.20), (0, 1.26, -0.88, 0.145), (0, 1.37, -1.05, 0.11)), 0.10, ""),
    (limb((0, 0.90, -0.72, 0.045), (0, 1.08, -0.94, 0.03)), 0.10, ""),
    (limb((0, 1.42, -1.07, 0.112), (0, 1.33, -1.22, 0.098), (0, 1.21, -1.40, 0.078)), 0.05, ""),
    (both(ball, (0.065, 1.30, -1.12), (0.055, 0.08, 0.09)), 0.05, ""),
    (limb((0, 1.20, -1.15, 0.05), (0, 1.14, -1.38, 0.045)), 0.05, ""),
    (ball((0, 1.19, -1.44), (0.098, 0.078, 0.075)), 0.035, "skin"),
    (both(ball, (0.085, 1.40, -1.16), (0.035, 0.025, 0.04)), 0.03, ""),
    (both(ball, (0.097, 1.372, -1.172), (0.021, 0.025, 0.029)), 0.004, "dark"),
    (both(ball, (0.045, 1.215, -1.508), (0.02, 0.017, 0.014)), 0.004, "dark"),
    (both_limbs((0.09, 1.45, -1.03, 0.03), (0.17, 1.455, -1.02, 0.042), (0.25, 1.42, -1.01, 0.03), (0.29, 1.395, -1.01, 0.012)),
     0.02, ""),
    (both_limbs((0.07, 1.50, -1.06, 0.027), (0.14, 1.55, -1.07, 0.022), (0.175, 1.62, -1.09, 0.013), (0.172, 1.67, -1.1, 0.006)),
     0.008, "horn"),
    (ball((0, 1.50, -1.06), (0.075, 0.045, 0.06)), 0.03, ""),
    (ball((0, 0.65, 0.45), (0.135, 0.115, 0.165)), 0.05, "skin"),
    (both_limbs((0.06, 0.55, 0.38, 0.02), (0.065, 0.47, 0.38, 0.014)), 0.015, "skin"),
    (both_limbs((0.06, 0.55, 0.52, 0.02), (0.065, 0.47, 0.52, 0.014)), 0.015, "skin"),
    (limb((0, 1.27, 0.80, 0.035), (0, 1.17, 0.90, 0.022), (0, 0.85, 0.925, 0.017), (0, 0.62, 0.92, 0.017)), 0.03, ""),
    (limb((0, 0.62, 0.92, 0.022), (0, 0.52, 0.92, 0.04), (0, 0.39, 0.92, 0.014)), 0.02, ""),
]
# Legs hang from 0, 0, 0, which is the hip.
FRONT = [
    (limb((0, 0.05, 0, 0.115), (0, -0.16, 0.01, 0.085), (0, -0.40, -0.01, 0.055), (0, -0.66, 0, 0.040), (0, -0.74, -0.01, 0.046)),
     0.01, ""),
    (ball((0, -0.41, -0.02), (0.058, 0.065, 0.058)), 0.03, ""),
    (limb((0, -0.77, -0.02, 0.050), (0, -0.80, -0.03, 0.054)), 0.012, "horn"),
]
BACK = [
    (limb((0, 0.05, -0.02, 0.15), (0, -0.16, -0.01, 0.105), (0, -0.38, 0.075, 0.056), (0, -0.66, 0.045, 0.042), (0, -0.75, 0.03, 0.047)),
     0.01, ""),
    (ball((0, -0.38, 0.085), (0.046, 0.07, 0.055)), 0.03, ""),
    (limb((0, -0.77, 0.02, 0.050), (0, -0.80, 0.01, 0.054)), 0.012, "horn"),
]
CHANNELS = {"skin": 0, "horn": 1, "dark": 2}


def far_from(shapes, p):
    total = shapes[0][0](p)
    for shape, soft, _ in shapes[1:]:
        total = melt(total, shape(p), soft)
    return total


def what_is_at(shapes, p):
    paint = np.zeros((len(p), 4))
    paint[:, 3] = 1
    away = np.array([shape(p) for shape, _, _ in shapes])
    for made_of, channel in CHANNELS.items():
        mine = [i for i, shape in enumerate(shapes) if shape[2] == made_of]
        others = [i for i, shape in enumerate(shapes) if shape[2] != made_of]
        if mine:
            lead = away[others].min(0) - away[mine].min(0)
            paint[:, channel] = np.clip(lead / 0.012 + 0.5, 0, 1)
    return paint


def skin(shapes, low, high, triangles, floor=None):
    axes = [np.arange(a, b, GRID) for a, b in zip(low, high)]
    grid = np.stack(np.meshgrid(*axes, indexing="ij"), -1)
    field = far_from(shapes, grid)
    if floor is not None:
        field = np.maximum(field, floor - grid[..., 1])
    points, faces, _, _ = marching_cubes(field, 0.0, spacing=(GRID,) * 3)
    points = points + np.array(low)
    points, faces = fast_simplification.simplify(points.astype(np.float32), faces, target_count=triangles)
    step = 0.004
    slope = np.stack([far_from(shapes, points + step * axis) - far_from(shapes, points - step * axis)
                      for axis in np.eye(3)], -1)
    normals = slope / np.maximum(np.linalg.norm(slope, axis=1, keepdims=True), 1e-6)
    mesh = trimesh.Trimesh(points, faces, vertex_normals=normals, process=False)
    if mesh.volume < 0:
        mesh.invert()
        mesh.vertex_normals = normals
    mesh.visual.vertex_colors = (what_is_at(shapes, points) * 255).astype(np.uint8)
    return mesh


def main():
    scene = trimesh.Scene()
    parts = {
        "body": skin(BODY, (-0.42, 0.33, -1.6), (0.43, 1.76, 1.05), 9000),
        "front_leg": skin(FRONT, (-0.2, -0.9, -0.2), (0.2, 0.25, 0.25), 1100, -0.82),
        "back_leg": skin(BACK, (-0.25, -0.9, -0.25), (0.25, 0.3, 0.25), 1100, -0.82),
    }
    for name, mesh in parts.items():
        scene.add_geometry(mesh, node_name=name, geom_name=name)
        print(name, len(mesh.faces), mesh.bounds.round(2).tolist())
    scene.export(sys.argv[1] + "/cow.glb")


if __name__ == "__main__":
    main()
