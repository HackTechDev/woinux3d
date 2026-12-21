"""Genere woinux2_impression.blend et .stl : un volume etanche de 100 mm, puis le controle."""
import math,os,sys
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import bpy,bmesh
import numpy as np
from mathutils import Vector
import woinux
from mathutils.bvhtree import BVHTree
OUT=os.path.join(woinux.sortie(),'woinux2_impression.blend');STL=OUT[:-5]+'stl'
woinux.construire(imp=True)
sc,col,root,obj=woinux.sc,woinux.col,woinux.root,woinux.obj
parts=[o for o in col.objects if o.type=='MESH'];body=bpy.data.objects['Corps']
def boo(t,op):
    d=body.modifiers.new('b','BOOLEAN');d.object=t;d.operation=op;d.solver='MANIFOLD'
    if hasattr(d,'material_mode'):d.material_mode='TRANSFER'
    bpy.context.view_layer.objects.active=body
    n=len(body.data.polygons);bpy.ops.object.modifier_apply(modifier='b');print('BOOL',op,t.name,n,'->',len(body.data.polygons))
    bpy.data.objects.remove(t)
for o in parts:
    bm=bmesh.new();bm.from_mesh(o.data)
    if any(not e.is_manifold for e in bm.edges):print('NON FERME',o.name)
    if bm.calc_volume(signed=True)<0:bmesh.ops.reverse_faces(bm,faces=bm.faces);bm.to_mesh(o.data)
    bm.free()
for o in parts:
    if o is not body:boo(o,'UNION')
c=1.5 # coupe du dessous
boo(obj('coupe',[(x,y,z) for z in(-20,c) for x,y in((-90,-90),(90,-90),(90,90),(-90,90))],[(3,2,1,0),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)],'body'),'DIFFERENCE')
o=body;o.name=o.data.name='Woinux_impression';o.parent=None
bm=bmesh.new();bm.from_mesh(o.data)
zs=[v.co.z for v in bm.verts];k=100/(max(zs)-min(zs));z0=min(zs)
for v in bm.verts:v.co=Vector((v.co.x*k,v.co.y*k,(v.co.z-z0)*k))
bmesh.ops.triangulate(bm,faces=bm.faces)
bmesh.ops.dissolve_degenerate(bm,dist=.002,edges=bm.edges)
bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>3])
bm.to_mesh(o.data)
o.data.shade_smooth();o.data.set_sharp_from_angle(angle=math.radians(40))
bpy.data.objects.remove(root)
col.name='Impression 3D'
sc.unit_settings.system='METRIC';sc.unit_settings.scale_length=.001;sc.unit_settings.length_unit='MILLIMETERS'
bpy.ops.object.select_all(action='DESELECT');o.select_set(True);bpy.context.view_layer.objects.active=o
bpy.ops.wm.stl_export(filepath=STL,export_selected_objects=True,global_scale=1,use_scene_unit=False)
bpy.context.preferences.filepaths.save_version=0
for scr in bpy.data.screens:
    for a in scr.areas:
        for sp in a.spaces:
            if sp.type=='VIEW_3D':sp.clip_end=10000
bpy.ops.wm.save_as_mainfile(filepath=OUT)
# --- controle sur le STL relu
bpy.ops.wm.stl_import(filepath=STL);t=bpy.context.object
bm=bmesh.new();bm.from_mesh(t.data)
nm=sum(not e.is_manifold for e in bm.edges)
print('faces',len(bm.faces),'aretes non-manifold',nm,'sommets nm',sum(not v.is_manifold for v in bm.verts))
seen=set();comps=[]
for v in bm.verts:
    if v in seen:continue
    st=[v];seen.add(v);n=0
    while st:
        q=st.pop();n+=1
        for e in q.link_edges:
            w=e.other_vert(q)
            if w not in seen:seen.add(w);st.append(w)
    comps.append(n)
print('composants',comps)
bv=BVHTree.FromBMesh(bm,epsilon=0);fs=list(bm.faces)
croix=sum(1 for a,b in bv.overlap(bv) if a<b and not set(fs[a].verts)&set(fs[b].verts))
print('paires qui se croisent',croix)
V=bm.calc_volume(signed=True);C=Vector()
for f in fs:
    a,b,d=[v.co for v in f.verts];C+=(a+b+d)*(a.dot(b.cross(d))/24)
C/=V
print('volume cm3',round(V/1000,1),'centre de gravite',tuple(round(x,1) for x in C))
print('dimensions mm',[round(max(v.co[i] for v in bm.verts)-min(v.co[i] for v in bm.verts),1) for i in range(3)])
b=[f for f in fs if all(v.co.z<.01 for v in f.verts)]
P=[v.co for f in b for v in f.verts]
print('appui mm2',round(sum(f.calc_area() for f in b)),'x',round(min(p.x for p in P)),round(max(p.x for p in P)),'y',round(min(p.y for p in P)),round(max(p.y for p in P)))
if nm or croix or len(comps)!=1:sys.exit('ERREUR : le maillage n\'est pas imprimable')
