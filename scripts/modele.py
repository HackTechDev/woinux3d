"""Genere woinux2.blend : modele en couleurs, camera et eclairage."""
import math,os,sys
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import bpy,bmesh
import numpy as np
from mathutils import Vector
import woinux
woinux.construire()
sc,mat=woinux.sc,woinux.mat
# --- scene
st=bpy.data.collections.new('Studio');sc.collection.children.link(st)
me=bpy.data.meshes.new('Sol');n=12
prof=[(-12,0),(3,0)]+[(3+2*math.sin(t),2-2*math.cos(t)) for t in np.linspace(.1,math.pi/2,12)]+[(5,9)]
me.from_pydata([(x,y,z) for y,z in prof for x in(-40,40)],[],[(2*i,2*i+1,2*i+3,2*i+2) for i in range(len(prof)-1)])
fl=bpy.data.objects.new('Fond',me);st.objects.link(fl);me.shade_smooth();me.materials.append(mat('Fond','#e9e6e2',.9,0))
T=Vector((0,0,.95))
def aim(o):o.rotation_euler=(T-o.location).to_track_quat('-Z','Y').to_euler()
for n,loc,e,sz in(('Cle',(-3,-4,4.5),230,2.5),('Appoint',(4,-3.5,2),70,3),('Contre',(1.5,3,4),160,2)):
    l=bpy.data.lights.new(n,'AREA');l.energy=e;l.size=sz;o=bpy.data.objects.new(n,l);st.objects.link(o);o.location=loc;aim(o)
w_=bpy.data.worlds.new('Monde');sc.world=w_;w_.use_nodes=True
for x in w_.node_tree.nodes:
    if x.type=='BACKGROUND':x.inputs[0].default_value=(.8,.85,.9,1);x.inputs[1].default_value=.45
cd=bpy.data.cameras.new('Camera');cd.lens=95;cam=bpy.data.objects.new('Camera',cd);st.objects.link(cam);sc.camera=cam
cam.location=(-2.6,-6.4,1.7);aim(cam)
sc.render.engine='CYCLES';sc.cycles.samples=64;sc.cycles.use_denoising=True
sc.view_settings.view_transform='Standard'
sc.render.resolution_x=sc.render.resolution_y=1080
sc.render.filepath='//woinux_render.png'
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(woinux.sortie(),'woinux2.blend'))
