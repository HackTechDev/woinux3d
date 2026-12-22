"""Genere woinux2_poils.blend : pelage court et crete de soies sur le dos."""
import math,os,sys
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import bpy,bmesh
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
import woinux,studio
from woinux import CX,GY,S
rng=np.random.default_rng(7)
def poil_mat(n,h,clair):
    """Fibre dont la teinte varie d'un poil a l'autre et s'eclaircit vers la pointe."""
    m=woinux.mat(n,h,.55,0);t=m.node_tree;b=next(x for x in t.nodes if x.type=='BSDF_PRINCIPLED')
    i=t.nodes.new('ShaderNodeHairInfo');r=t.nodes.new('ShaderNodeValToRGB');a=t.nodes.new('ShaderNodeMath');a.operation='MULTIPLY_ADD'
    t.links.new(i.outputs['Random'],a.inputs[0]);a.inputs[1].default_value=.5;t.links.new(i.outputs['Intercept'],a.inputs[2])
    r.color_ramp.elements[0].color=woinux.lin(h);r.color_ramp.elements[1].color=woinux.lin(clair);r.color_ramp.elements[1].position=1
    t.links.new(a.outputs[0],r.inputs[0]);t.links.new(r.outputs[0],b.inputs['Base Color']);return m
def semer(o,n,garder):
    """Tire n points au hasard sur une piece, uniformement en surface."""
    me=o.data;me.calc_loop_triangles();V=np.array([v.co for v in me.vertices]);T=np.array([t.vertices for t in me.loop_triangles])
    a,b,c=V[T[:,0]],V[T[:,1]],V[T[:,2]];N=np.cross(b-a,c-a);A=np.linalg.norm(N,axis=1);N/=A[:,None]
    i=rng.choice(len(T),n,p=A/A.sum());u,v=rng.random((2,n));f=u+v>1;u[f],v[f]=1-u[f],1-v[f]
    P=a[i]+(b-a)[i]*u[:,None]+(c-a)[i]*v[:,None];N=N[i];k=np.array([garder(Vector(p)) for p in P]);return P[k],N[k]
def meches(nom,P,D,L,courbure,rayon,m,k):
    """Un poil par ligne de P : direction D, longueur L, puis flechit selon `courbure`."""
    n=len(P);t=np.linspace(0,1,k)[None,:,None];X=P[:,None]+(D[:,None]*t+courbure[:,None]*t*t)*L[:,None,None]
    c=bpy.data.hair_curves.new(nom);c.add_curves([k]*n)
    c.attributes['position'].data.foreach_set('vector',X.astype('f').ravel())
    r=c.attributes.get('radius') or c.attributes.new('radius','FLOAT','POINT')
    r.data.foreach_set('value',np.tile(rayon*(1-.85*np.linspace(0,1,k)),n).astype('f'))
    c.materials.append(m);o=bpy.data.objects.new(nom,c);woinux.col.objects.link(o);o.parent=woinux.root;return n
def norme(a):return a/np.linalg.norm(a,axis=1)[:,None]
hw,dep=woinux.construire();O=bpy.data.objects
def arbre(noms):
    B=[]
    for n in noms:
        bm=bmesh.new();bm.from_mesh(O[n].data);B.append(BVHTree.FromBMesh(bm));bm.free()
    return B
visage=arbre(['Ventre','Oeil_G','Oeil_D','Groin','Arcade_G','Arcade_D','Defense_G','Defense_D','Bouche','Langue','Dent_haut_G','Dent_haut_D','Dent_bas_G','Dent_bas_D'])
reste=arbre(['Sabot_G','Sabot_D','Aileron_G','Aileron_D','Queue_1','Queue_2'])
def loin(p,B,d):return all((b.find_nearest(p,d) or (None,))[0] is None for b in B)
def contour(o):
    X,Z=[[v.co[i] for v in o.data.vertices] for i in(0,2)]
    return (max(X)+min(X))/2,(max(Z)+min(Z))/2,(max(X)-min(X))/2,(max(Z)-min(Z))/2
YEUX=[contour(O['Oeil_'+s]) for s in 'GD']
def dehors(p):
    """Hors des yeux et du groin, qui recouvrent le corps."""
    if p.y<0 and ((p.x/S+CX-55.9)/24.3)**2+((GY-p.z/S-72.95)/27.7)**2<1:return False
    if p.y<0 and any(((p.x-c)/a)**2+((p.z-d)/b)**2<1 for c,d,a,b in YEUX):return False
    return loin(p,visage,.022) and loin(p,reste,.012) and p.z>.04
brun=poil_mat('Poil','#5e3b20','#a87c55');soie=poil_mat('Soie','#22150c','#6b4527')
P,N=semer(O['Corps'],42000,dehors);n=len(P)
D=norme(N*.55+np.array([0,.25,-.9])+rng.normal(0,.16,(n,3)));D=norme(D+N*np.clip(.3-(D*N).sum(1),0,None)[:,None])
tot=meches('Pelage_corps',P,D,rng.uniform(.045,.075,n),np.tile([0,0,-.12],(n,1))+rng.normal(0,.06,(n,3)),.0022,brun,4)
for s,k in(('G',-1),('D',1)):
    P,N=semer(O['Aileron_'+s],4500,lambda p:abs(p.x)>.66);n=len(P)
    D=norme(N*.4+np.array([k*.9,0,-.25])+rng.normal(0,.12,(n,3)))
    tot+=meches('Pelage_aileron_'+s,P,D,rng.uniform(.03,.05,n),rng.normal(0,.05,(n,3)),.002,brun,4)
# crete : du sommet du crane au bas du dos, plus longue sur la nuque
n=2600;u=rng.random(n)**.8;Y=8+u*60;W=np.array([hw(y) for y in Y]);x=rng.normal(0,1.5,n)
q=np.array([(hw(y+.2)-hw(y-.2))/.4 for y in Y])
P=np.stack([x*S,dep*np.sqrt(np.clip(W*W-x*x,0,None))*S-.004,(GY-Y)*S],1);N=norme(np.stack([x*.05,np.ones(n),dep*q],1))
D=norme(N+np.array([0,.1,-.25])+rng.normal(0,.1,(n,3)))
L=(.09+.15*np.exp(-((u-.3)/.28)**2))*rng.uniform(.75,1.1,n)
tot+=meches('Crete',P,D,L,np.tile([0,.05,-.45],(n,1))+rng.normal(0,.06,(n,3)),.0042,soie,7)
print('POILS',tot)
peau=woinux.M['body'].node_tree.nodes['Principled BSDF'].inputs
peau['Base Color'].default_value=woinux.lin('#4d301b');peau['Coat Weight'].default_value=0;peau['Roughness'].default_value=.9
studio.installer();sc=woinux.sc;sc.cycles_curves.shape='RIBBONS'
cam=sc.camera
for f,v in((1,(-2.6,-6.4,1.7)),(2,(-5.4,4.3,2.1))):
    cam.location=v;studio.viser(cam);cam.keyframe_insert('location',frame=f);cam.keyframe_insert('rotation_euler',frame=f)
fl=O['Fond']
for f,r in((1,0),(2,math.pi)):fl.rotation_euler.z=r;fl.keyframe_insert('rotation_euler',index=2,frame=f)
sc.frame_start,sc.frame_end=1,2;sc.frame_set(1);sc.render.filepath='//woinux_poils_'
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(woinux.sortie(),'woinux2_poils.blend'),compress=True)
