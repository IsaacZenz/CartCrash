"""Clay to shape animals with: round forms that melt into each other, turned into one skin.

Animals face -Z and stand at 0, in metres. The vertex colors aren't colors. They tell
obstacles/looks/animal_coat.gdshader what is where: red is bare pink skin, green is horn and hoof,
blue is the dark of eyes and nostrils.
"""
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


def box_around(shapes):
    """Tries a rough grid first, to see how big it is."""
    axis = np.arange(-2.2, 2.8, 0.05)
    grid = np.stack(np.meshgrid(axis, axis, axis, indexing="ij"), -1)
    inside = grid[far_from(shapes, grid) < 0.05]
    return inside.min(0) - 0.08, inside.max(0) + 0.08


def skin(shapes, triangles, floor=None):
    low, high = box_around(shapes)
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
