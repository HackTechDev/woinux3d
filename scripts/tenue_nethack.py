"""Genere woinux2_nethack.blend : tenue NetHack (tunique couleur parchemin, casque de fer nain, bulle) et boucle animee de 4 s.

Logo : logos/nethack.png, marque du NetHack DevTeam, pose en decalcomanie sur la tunique.
"""
import math,os,sys
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import bpy
import numpy as np
import woinux,tenue,accessoires
from accessoires import anneau,boule
from woinux import CX,GY,loft
IMAGE=os.path.join(woinux.RACINE,'logos','nethack.png')
def encre():
    m=woinux.M.get('decal')
    if m:return m
    m=woinux.mat('Logo NetHack','#1c140a',.7,0);N=m.node_tree.nodes;b=next(x for x in N if x.type=='BSDF_PRINCIPLED')
    t=N.new('ShaderNodeTexImage');t.image=bpy.data.images.load(IMAGE);t.image.pack();t.extension='CLIP'
    m.node_tree.links.new(t.outputs['Alpha'],b.inputs['Alpha']);woinux.M['decal']=m;return m
def logo(n,cx,cy,h,miroir,f):
    """Decalcomanie de largeur 2,5h (2,1h dans le dos), qui epouse la surface f ; vue de dos, l'image est retournee pour rester lisible."""
    dos=n=='Logo_dos';encre();L=(2.1 if dos else 2.5)*h;H=L*167/500;nx,ny=64,22
    V=[];F=[];UV=[]
    for j in range(ny+1):
        for i in range(nx+1):
            X=cx-L/2+L*i/nx;Y=cy-H/2+H*j/ny;V.append((X-CX,f(X,Y)+(.15 if dos else -.15),GY-Y))
            UV.append((1-i/nx if dos else i/nx,1-j/ny))
    F=[(j*(nx+1)+i,j*(nx+1)+i+1,(j+1)*(nx+1)+i+1,(j+1)*(nx+1)+i) for j in range(ny) for i in range(nx)]
    if dos:F=[t[::-1] for t in F]
    o=woinux.obj(n,V,F,'decal');uv=o.data.uv_layers.new(name='UV')
    for p in o.data.polygons:
        for k in p.loop_indices:uv.data[k].uv=UV[o.data.loops[k].vertex_index]
    return o
def casque(hw,dep):
    """Casque de fer nain : calotte, bord roule et rivets."""
    woinux.M['fer']=accessoires.metal('Fer','#9a9ea4',.38)
    def w(Y):return hw(min(102,Y+1.3))+1.6
    B=21;loft('Casque',[anneau(w(Y),dep*w(Y),GY-Y) for Y in np.linspace(B,4.9,44)],'fer')
    woinux.tube('Casque_bord',anneau(w(B)+.4,dep*w(B)+.4,GY-B,n=96),[1.5]*96,'fer',True)
    for a in np.linspace(0,TAU:=2*math.pi,14,endpoint=False):
        boule('Casque_rivet_%d'%round(math.degrees(a)),((w(B-3)+.2)*math.cos(a),(dep*w(B-3)+.2)*math.sin(a),GY-B+3),.8,'fer')
    woinux.tube('Casque_crete',[(0,dep*w(Y)*s*.999+(-.1 if s<0 else .1),GY-Y) for s in(-1,) for Y in np.linspace(B-2,6,12)]+[(0,0,GY-4.2)]+[(0,dep*w(Y)*.999+.1,GY-Y) for Y in np.linspace(6,B-2,12)],[1.1]*25,'fer')
if __name__=='__main__':
    tenue.generer('NetHack','woinux_nethack','#e3d3a6','#7a5a2e',logo,casque,('Welcome to','NetHack!'),'#3a2a10')
