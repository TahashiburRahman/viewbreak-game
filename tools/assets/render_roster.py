import bpy
from pathlib import Path
from mathutils import Vector
p=Path(__file__).resolve().parent
(p/'renders').mkdir(exist_ok=True)
bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
def look(obj,target):obj.rotation_euler=(Vector(target)-obj.location).to_track_quat('-Z','Y').to_euler()
ground=bpy.data.materials.new('Matte ground');ground.diffuse_color=(.085,.12,.16,1)
bpy.ops.mesh.primitive_plane_add(size=200);bpy.context.object.data.materials.append(ground);bpy.context.object.location.z=-.009
s=bpy.context.scene;s.render.engine='CYCLES';s.cycles.samples=16;s.cycles.use_denoising=False;s.render.threads_mode='FIXED';s.render.threads=4
s.world.color=(.29,.29,.29)
for loc,power,size in [((1,4,8),1250,6),((-4,-1,4),500,5)]:
    bpy.ops.object.light_add(type='AREA',location=loc);l=bpy.context.object;l.data.energy=power;l.data.shape='DISK';l.data.size=size;look(l,(0,0,.5))
bpy.ops.object.camera_add();c=bpy.context.object;s.camera=c;c.data.type='ORTHO';c.data.ortho_scale=2.27
c.location=(3,6,3.2);look(c,(0,0,.91))
s.render.resolution_x=280;s.render.resolution_y=335;s.render.resolution_percentage=100
for name in ('courier','aiko','mateo','nabil','luna','amara','arjun','imani','ines','solveig','robot','alien','zombie','monster'):
    before=set(s.objects)
    bpy.ops.import_scene.gltf(filepath=str(p/(name+'.glb')))
    new=set(s.objects)-before
    s.render.filepath=str(p/'renders'/(name+'.png'));bpy.ops.render.render(write_still=True)
    for obj in new:bpy.data.objects.remove(obj,do_unlink=True)
