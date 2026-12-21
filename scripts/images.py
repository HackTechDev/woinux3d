"""Rend les images du README a partir de woinux2.blend et du STL.

Arguments apres -- : noms des images a rendre (toutes par defaut).
"""
import os,sys
import bpy
from mathutils import Vector
sc=bpy.context.scene;cam=sc.camera;T=Vector((0,0,.95));R=os.path.dirname(os.path.dirname(os.path.abspath(__file__)));D=os.path.join(R,'images','')
CHOIX=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
sc.cycles.samples=24;sc.render.resolution_x=sc.render.resolution_y=800
def shot(n,loc):
    if CHOIX and n not in CHOIX:return
    cam.location=loc;cam.rotation_euler=(T-cam.location).to_track_quat('-Z','Y').to_euler()
    sc.render.filepath=D+n+'.png';bpy.ops.render.render(write_still=True)
f=bpy.data.objects['Fond']
shot('woinux_3d',(-2.6,-6.4,1.7));shot('woinux_profil',(5.6,-4,1.6))
f.rotation_euler.z=3.14159;shot('woinux_dos',(-3,6.2,2));f.rotation_euler.z=0
for o in bpy.data.collections['Woinux'].objects:o.hide_render=True
m=bpy.data.materials.new('pla');m.use_nodes=True
b=next(x for x in m.node_tree.nodes if x.type=='BSDF_PRINCIPLED');b.inputs['Base Color'].default_value=(.32,.34,.37,1);b.inputs['Roughness'].default_value=.55
def stl(f,x=0,y=0,rz=0,e=.0194):
    bpy.ops.wm.stl_import(filepath=os.path.join(R,f));o=bpy.context.object
    o.scale=(e,)*3;o.location=(x,y,0);o.rotation_euler.z=rz;o.data.shade_smooth();o.data.set_sharp_from_angle(angle=.7)
    o.data.materials.clear();o.data.materials.append(m);return o
o=stl('woinux2_impression.stl')
shot('woinux_impression',(-2.6,-6.4,1.7))
o.hide_render=True;e=.0105;T.z=.42
stl('variantes/woinux_porte_cles.stl',-.82,-.2,.25,e);stl('variantes/woinux_tirelire.stl',.12,.2,2.6,e);stl('variantes/woinux_tirelire_bouchon.stl',.85,-.45,0,e)
sc.render.resolution_y=500
shot('woinux_variantes',(0,-6.6,2.6))
