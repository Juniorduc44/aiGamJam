"""Render the checked-in fitted mesh in a fresh Blender background process."""
from pathlib import Path
from math import pi
import sys

import bpy
from mathutils import Matrix, Vector

if not bpy.app.background or "--" not in sys.argv:
    raise RuntimeError("See frame19.md for background invocation and output path")
output = Path(sys.argv[sys.argv.index("--") + 1]).resolve()
source = Path(__file__).resolve().with_name("frame19.glb")
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=str(source))
scene = bpy.context.scene
mesh, = [obj for obj in scene.objects if obj.type == "MESH"]
if len(mesh.data.polygons) != 16400:
    raise RuntimeError("Unexpected Frame 19 mesh")

# Same angle and centering as the Frame shortcut, in Blender's Z-up space.
corners = [mesh.matrix_world @ Vector(p) for p in mesh.bound_box]
center = sum(corners, Vector()) / len(corners)
scale = 5.3 / max(mesh.dimensions)
pose = Matrix.Rotation(.13, 4, "X") @ Matrix.Rotation(.28, 4, "Z")
mesh.matrix_world = pose @ Matrix.Scale(scale, 4) @ Matrix.Translation(-center) @ mesh.matrix_world

scene.render.engine = "CYCLES"
scene.cycles.samples = 64
scene.cycles.seed = 19
scene.cycles.use_denoising = False
scene.cycles.max_bounces = 3
scene.render.resolution_x = 1920
scene.render.resolution_y = 1156
scene.render.resolution_percentage = 100
scene.render.image_settings.file_format = "PNG"
scene.render.image_settings.color_mode = "RGB"
scene.view_settings.view_transform = "AgX"
scene.view_settings.look = "AgX - Medium High Contrast"

cam = bpy.data.cameras.new("Review")
camera = bpy.data.objects.new(cam.name, cam)
scene.collection.objects.link(camera)
camera.location = (0, -18, 0)
camera.rotation_euler.x = pi / 2
cam.type = "ORTHO"
cam.ortho_scale = 7.1
scene.camera = camera

world = bpy.data.worlds.new("Studio")
scene.world = world
world.use_nodes = True
nodes, links = world.node_tree.nodes, world.node_tree.links
sky = nodes["Background"]
sky.inputs[0].default_value = (.62, .68, .74, 1)
sky.inputs[1].default_value = .68
camera_ray = nodes.new("ShaderNodeLightPath")
mix = nodes.new("ShaderNodeMixShader")
card = nodes.new("ShaderNodeBackground")
card.inputs[0].default_value = (.32, .355, .38, 1)
links.new(camera_ray.outputs["Is Camera Ray"], mix.inputs[0])
links.new(sky.outputs[0], mix.inputs[1])
links.new(card.outputs[0], mix.inputs[2])
links.new(mix.outputs[0], nodes["World Output"].inputs[0])

for name, location, power, width, color in [
    ("Key", (-5, -7, 7), 1500, 5, (1, .9, .8)),
    ("Rim", (5, 1, 6), 1900, 6, (.74, .85, 1)),
    ("Fill", (3, -4, -2), 300, 5, (.94, .97, 1)),
]:
    lamp = bpy.data.lights.new(name, "AREA")
    lamp.energy, lamp.size, lamp.color, lamp.shape = power, width, color, "DISK"
    obj = bpy.data.objects.new(name, lamp)
    scene.collection.objects.link(obj)
    obj.location = location
    obj.rotation_euler = (-Vector(location)).to_track_quat("-Z", "Y").to_euler()

scene.render.filepath = str(output)
bpy.ops.render.render(write_still=True)
