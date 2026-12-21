"""Operations sur les volumes a imprimer : fusion, mise a l'echelle, controle."""
import math,sys
import bpy,bmesh
from mathutils import Vector
from mathutils.bvhtree import BVHTree
import woinux

COUPE=1.5  # px retires sous les pieds pour obtenir un appui plat

def booleen(cible,outil,op,garder=False):
    d=cible.modifiers.new('b','BOOLEAN');d.object=outil;d.operation=op;d.solver='MANIFOLD';d.material_mode='TRANSFER'
    bpy.context.view_layer.objects.active=cible
    bpy.ops.object.modifier_apply(modifier='b')
    if not garder:bpy.data.objects.remove(outil)
    return cible

def orienter(o):
    """Verifie que la piece est fermee et tourne ses faces vers l'exterieur."""
    bm=bmesh.new();bm.from_mesh(o.data)
    if any(not e.is_manifold for e in bm.edges):sys.exit(f'ERREUR : {o.name} n\'est pas ferme')
    if bm.calc_volume(signed=True)<0:bmesh.ops.reverse_faces(bm,faces=bm.faces);bm.to_mesh(o.data)
    bm.free();return o

def boite(n,a,b,mat='body'):
    v=[(x,y,z) for z in(a[2],b[2]) for x,y in((a[0],a[1]),(b[0],a[1]),(b[0],b[1]),(a[0],b[1]))]
    return woinux.obj(n,v,[(3,2,1,0),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)],mat)

def couper_dessous(o):return booleen(o,boite('coupe',(-90,-90,-20),(90,90,COUPE)),'DIFFERENCE')

def pieces():return [orienter(o) for o in woinux.col.objects if o.type=='MESH']

def fusionner():
    """Reunit toutes les pieces dans le corps et aplatit le dessous."""
    P=pieces();corps=bpy.data.objects['Corps']
    for o in P:
        if o is not corps:booleen(corps,o,'UNION')
    return couper_dessous(corps)

def echelle(hauteur=100):
    """Facteur unites Blender -> mm pour un personnage de cette hauteur."""
    c=bpy.data.objects['Corps'];return hauteur/(max(v.co.z for v in c.data.vertices)-COUPE*woinux.S)

def en_mm(o,nom,k):
    o.name=o.data.name=nom;o.parent=None
    bm=bmesh.new();bm.from_mesh(o.data);z0=COUPE*woinux.S
    for v in bm.verts:v.co=Vector((v.co.x*k,v.co.y*k,(v.co.z-z0)*k))
    bmesh.ops.triangulate(bm,faces=bm.faces)
    bmesh.ops.dissolve_degenerate(bm,dist=.002,edges=bm.edges)
    bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>3])
    bm.to_mesh(o.data);bm.free()
    o.data.shade_smooth();o.data.set_sharp_from_angle(angle=math.radians(40))
    return o

def scene_mm():
    if woinux.root.name in bpy.data.objects:bpy.data.objects.remove(woinux.root)
    woinux.col.name='Impression 3D'
    u=woinux.sc.unit_settings;u.system='METRIC';u.scale_length=.001;u.length_unit='MILLIMETERS'
    for scr in bpy.data.screens:
        for a in scr.areas:
            for sp in a.spaces:
                if sp.type=='VIEW_3D':sp.clip_end=10000

def exporter_stl(o,f):
    bpy.ops.object.select_all(action='DESELECT');o.select_set(True);bpy.context.view_layer.objects.active=o
    bpy.ops.wm.stl_export(filepath=f,export_selected_objects=True,global_scale=1,use_scene_unit=False)

def enregistrer(f):
    bpy.context.preferences.filepaths.save_version=0
    bpy.ops.wm.save_as_mainfile(filepath=f)

def composants(bm):
    vus=set();n=0
    for v in bm.verts:
        if v in vus:continue
        n+=1;pile=[v];vus.add(v)
        while pile:
            for e in pile.pop().link_edges:
                for w in e.verts:
                    if w not in vus:vus.add(w);pile.append(w)
    return n

def controler(f,attendus=1):
    """Relit le STL et arrete le script s'il n'est pas imprimable."""
    bpy.ops.wm.stl_import(filepath=f);t=bpy.context.object
    bm=bmesh.new();bm.from_mesh(t.data);fs=list(bm.faces);bv=BVHTree.FromBMesh(bm,epsilon=0)
    nm=sum(not e.is_manifold for e in bm.edges)+sum(not v.is_manifold for v in bm.verts)
    croix=sum(1 for a,b in bv.overlap(bv) if a<b and not set(fs[a].verts)&set(fs[b].verts))
    n=composants(bm);V=bm.calc_volume(signed=True);C=Vector()
    for g in fs:
        a,b,d=[v.co for v in g.verts];C+=(a+b+d)*(a.dot(b.cross(d))/24)
    C/=V;P=[v.co for v in bm.verts];z=min(p.z for p in P)
    dim=[round(max(p[i] for p in P)-min(p[i] for p in P),1) for i in range(3)]
    base=[g for g in fs if all(v.co.z<z+.01 for v in g.verts)]
    print(f"CONTROLE {f.split('/')[-1]} : {len(fs)} faces, non-manifold {nm}, croisements {croix}, morceaux {n}, "
          f"volume {V/1000:.1f} cm3, dimensions {dim} mm, appui {sum(g.calc_area() for g in base):.0f} mm2, centre de gravite {[round(x,1) for x in C]}")
    bm.free();bpy.data.objects.remove(t)
    if nm or croix or n!=attendus or V<=0:sys.exit(f"ERREUR : {f} n'est pas imprimable")
