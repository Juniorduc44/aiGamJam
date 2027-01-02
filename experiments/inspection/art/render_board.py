"""Render isolated Godot mesh exports using two locked review angles."""
from pathlib import Path
import bpy,math,os,sys
from mathutils import Vector
d=Path(sys.argv[sys.argv.index("--")+1]).resolve()
for key in sys.argv[sys.argv.index('--')+2:]:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(d/(key+'.glb')))
    s=bpy.context.scene
    s.render.engine='CYCLES';s.cycles.samples=int(os.getenv('SAMPLES',9))
    s.cycles.use_denoising=False;s.cycles.max_bounces=3
    s.render.resolution_x=int(os.getenv('WIDTH',1152));s.render.resolution_y=round(s.render.resolution_x*.62)
    s.render.resolution_percentage=100
    s.render.image_settings.file_format='PNG';s.render.image_settings.color_mode='RGB'
    s.view_settings.view_transform='AgX';s.view_settings.look='AgX - Medium High Contrast'
    c=bpy.data.cameras.new('Review')
    cam=bpy.data.objects.new('Review',c);s.collection.objects.link(cam)
    cam.location=(0,-18,0);cam.rotation_euler.x=math.pi/2;s.camera=cam
    c.type='ORTHO';c.ortho_scale=14.2
    w=bpy.data.worlds.new('Sky');w.use_nodes=True;s.world=w
    nt=w.node_tree;nn=nt.nodes;l=nt.links
    bg=nn.get("Background");bg.inputs[0].default_value=(.62,.68,.74,1);bg.inputs[1].default_value=.68
    lp=nn.new("ShaderNodeLightPath");mx=nn.new('ShaderNodeMixShader');bg2=nn.new('ShaderNodeBackground');bg2.inputs[0].default_value=(.32,.355,.38,1)
    l.new(lp.outputs[0],mx.inputs[0]);l.new(bg.outputs[0],mx.inputs[1]);l.new(bg2.outputs[0],mx.inputs[2]);l.new(mx.outputs[0],nn.get("World Output").inputs[0])
    for j,(v,power,width,color) in enumerate([((-5,-7,7),2700,5.,(1,.9,.8)),((5,1,6),2700,6.,(.74,.85,1)),((3,-4,-2),300,5.,(.94,.97,1))]):
        lt=bpy.data.lights.new(str(j),'AREA');lt.energy=power;lt.size=width;lt.color=color;lt.shape='DISK'
        a=bpy.data.objects.new(str(j),lt);s.collection.objects.link(a);a.location=v;a.rotation_euler=(-Vector(v)).to_track_quat('-Z','Y').to_euler()
    s.render.filepath=str(d/(key+'.png'));bpy.ops.render.render(write_still=True)
