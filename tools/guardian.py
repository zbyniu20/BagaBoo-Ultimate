"""Generate the low-poly bell keeper for the distant landing. Blender 4.3."""
from pathlib import Path
import bpy
import math
from mathutils import Vector

bpy.ops.wm.read_factory_settings(use_empty=True)
colors = {'coat':'382960','mane':'573484','ink':'211842','face':'C3BBCB',
          'brass':'FFA43E','milk':'FFF0D7','eye':'16142B','jade':'0FD7BD'}
palette = {}
for key, value in colors.items():
    material = bpy.data.materials.new(key)
    material.diffuse_color = [((int(value[i:i+2],16)/255+0.055)/1.055)**2.4 for i in (0,2,4)] + [1]
    material.roughness=0.87
    palette[key] = material

def part(label,center,radii,color,detail=2,orient=None):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=detail,radius=1,location=center)
    obj=bpy.context.object
    obj.name=label
    obj.scale=radii
    if orient is not None:
        obj.rotation_euler=orient
    obj.data.materials.append(palette[color])
    return obj

def link(label,a,b,radius,color):
    axis=Vector(b)-Vector(a)
    part(label,(Vector(a)+Vector(b))*0.5,(radius,radius*0.94,axis.length*0.64),color,2,axis.to_track_quat('Z','Y').to_euler())

part('Cape',(0,0,0.12),(.42,.27,.46),'coat')
part('Bib',(0,-.214,.1),(.26,.084,.294),'face')
part('Mane',(0,0,.54),(.376,.28,.36),'mane')
part('Head',(0,-.09,.55),(.326,.27,.324),'coat')
part('Muzzle',(0,-.328,.422),(.173,.109,.149),'face')
part('Chin',(0,-.351,.366),(.151,.086,.091),'face')
part('Lips',(0,-.437,.375),(.075,.008,.012),'ink')
part('Hat',(0,0,.84),(.185,.174,.071),'brass')
part('Winder',(0,0,.94),(.067,.064,.067),'jade')
for s in (1,-1):
    part('Ear',(s*.328,-.036,.55),(.084,.061,.092),'mane')
    part('Mask',(s*.113,-.318,.584),(.15,.054,.123),'face')
    part('Eye',(s*.117,-.362,.582),(.081,.042,.082),'eye')
    part('Glint',(s*.117-.016,-.400,.611),(.024,.012,.024),'milk',1)
    part('Nostril',(s*.043,-.43,.47),(.021,.012,.017),'ink',1)
    link('Brow',(s*.035,-.372,.654),(s*.215,-.327,.695),.026,'ink')
    elbow=(s*.65,-.04,.025)
    wrist=(s*.83,-.25,.43 if s==1 else -.25)
    link('Shoulder',(s*.29,0,.326),elbow,.178,'mane')
    link('Arm',elbow,wrist,.153,'coat')
    part('Wrist',wrist,(.135,.121,.084),'brass')
    p=Vector(wrist)+Vector((0,-.065,.132*s))
    part('Palm',p,(.142,.1,.152),'coat')
    for f in (-1,0,1):
        link('Finger',p+Vector((.081*f,-.02,.08*s)),p+Vector((.103*f,-.04,(.235-abs(f)*.033)*s)),.045,'mane')
    link('Thumb',p+Vector((-.093*s,0,0)),p+Vector((-.185*s,-.067,.088*s)),.056,'mane')
    link('V',(s*.145,-.31,.184),(0,-.329,.064),.031,'brass')
part('Medal',(0,-.346,.04),(.073,.035,.077),'jade',1)
bpy.ops.object.select_all(action='SELECT')
bpy.context.view_layer.objects.active=bpy.context.selected_objects[0]
bpy.ops.object.join()
obj=bpy.context.object
obj.name="BellKeeper"
bpy.ops.object.origin_set(type='ORIGIN_CURSOR')
bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
out=Path(__file__).resolve().parents[1]/'game/assets/keeper.glb'
bpy.ops.export_scene.gltf(filepath=str(out), export_format='GLB', export_yup=True,export_cameras=False,export_animations=False)
