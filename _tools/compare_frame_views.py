"""Render both published game meshes in one neutral material for the image history.

Run with Blender in background mode. Write to a new directory outside the sources.
No scene, mesh, material or texture is saved back to the game.
"""
from math import pi
from pathlib import Path
import sys

import bpy
from mathutils import Matrix, Vector


ART = Path(__file__).resolve().parents[1] / "experiments" / "inspection" / "art"
MODELS = (("trial", "frame.glb", 19000), ("fitted", "frame19.glb", 16400))
# Fixed across both assets. Orientation follows the viewer's X pitch and Y yaw
# after glTF's Y-up to Blender's Z-up conversion. No per-model camera fitting.
VIEWS = (("side", .28, .13), ("above", 2.48, .70), ("below", -.62, -.64))


def studio():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    scene.cycles.samples = 24
    scene.cycles.seed = 19
    scene.cycles.max_bounces = 3
    scene.cycles.use_denoising = False
    scene.cycles.use_adaptive_sampling = False
    scene.render.resolution_x = 1080
    scene.render.resolution_y = 720
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = "JPEG"
    scene.render.image_settings.quality = 95
    scene.render.image_settings.color_mode = "RGB"
    scene.render.use_stamp = False
    scene.view_settings.view_transform = "AgX"
    scene.view_settings.look = "AgX - Medium High Contrast"
    scene.world = bpy.data.worlds.new("Neutral")
    scene.world.color = (.32, .355, .38)
    camera = bpy.data.cameras.new("Fixed")
    camera.type = "ORTHO"
    camera.ortho_scale = 8.1
    obj = bpy.data.objects.new("Camera", camera)
    scene.collection.objects.link(obj)
    obj.location = (0, -18, 0)
    obj.rotation_euler.x = pi / 2
    scene.camera = obj
    for name, position, power, size in (
        ("Key", (-5, -7, 7), 1300, 5),
        ("Rim", (5, 1, 6), 1600, 5),
        ("Fill", (3, -4, -2), 280, 4),
    ):
        light = bpy.data.lights.new(name, "AREA")
        light.energy, light.size, light.shape = power, size, "DISK"
        obj = bpy.data.objects.new(name, light)
        scene.collection.objects.link(obj)
        obj.location = position
        obj.rotation_euler = (-Vector(position)).to_track_quat("-Z", "Y").to_euler()
    clay = bpy.data.materials.new("Neutral clay")
    clay.diffuse_color = (.18, .205, .235, 1)
    clay.roughness = .47
    return scene, clay


def compare(output):
    output.mkdir(parents=True, exist_ok=False)
    for tag, filename, triangles in MODELS:
        scene, clay = studio()
        bpy.ops.import_scene.gltf(filepath=str(ART / filename))
        mesh, = (obj for obj in scene.objects if obj.type == "MESH")
        if len(mesh.data.loop_triangles) != triangles:
            raise ValueError(f"Review the history before comparing a changed {filename}")
        mesh.data.materials.clear()
        mesh.data.materials.append(clay)
        origin = Matrix.Translation((-.09, 0, .60)) @ mesh.matrix_world
        for view, yaw, pitch in VIEWS:
            # Both tilted views lift the far corner. Leave space above it.
            scene.camera.location.z = 0 if view == "side" else .76
            scene.camera.data.ortho_scale = 8.1 if view == "side" else 8.7
            pose = Matrix.Rotation(pitch, 4, "X") @ Matrix.Rotation(yaw, 4, "Z")
            mesh.matrix_world = pose @ origin
            scene.render.filepath = str(output / f"{tag}-{view}.jpg")
            bpy.ops.render.render(write_still=True)


if __name__ == "__main__":
    if not bpy.app.background or "--" not in sys.argv:
        raise SystemExit("Use Blender -b with -- followed by a fresh output directory")
    compare(Path(sys.argv[sys.argv.index("--") + 1]).resolve())
