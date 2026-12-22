"""Genere les variantes a imprimer dans variantes/ : porte-cles, version creuse, tirelire et son bouchon.

Argument apres -- : dossier de sortie (variantes/ par defaut).
"""
import math,os,sys
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import bpy,bmesh
import numpy as np
from mathutils import Matrix,Vector
from mathutils.bvhtree import BVHTree
import woinux,solide
from woinux import GY,TAU,loft
D=woinux.sortie()
if D==woinux.RACINE:D=os.path.join(D,'variantes')
os.makedirs(D,exist_ok=True)

def cercle(c,rx,ry,n=72):return [(c[0]+rx*math.cos(a),c[1]+ry*math.sin(a),c[2]) for a in np.linspace(0,TAU,n,endpoint=False)]
def finir(o,nom,k,rot=None):
    solide.en_mm(o,nom,k)
    if rot:  # couche la piece et la recentre sur le plateau
        o.data.transform(rot);V=[v.co for v in o.data.vertices]
        o.data.transform(Matrix.Translation([-(min(v[i] for v in V)+max(v[i] for v in V))/2 for i in(0,1)]+[-min(v.z for v in V)]))
    f=os.path.join(D,nom+'.stl');solide.exporter_stl(o,f);solide.controler(f)

# --- porte-cles : 50 mm sans l'anneau
woinux.construire(imp=True,renfort=1.8);k=solide.echelle(50)
woinux.tube('Anneau',[(8*math.cos(a),0,GY-6.1+5+8*math.sin(a)) for a in np.linspace(0,TAU,64,endpoint=False)],[2.9]*64,'body',True)
finir(solide.fusionner(),'woinux_porte_cles',k)

def cavite(hw,dep,t):
    """Interieur du corps, a t px de sa surface."""
    R=[]
    for Y in np.linspace(6.2+t,101.4-t,120):
        # erosion du profil par un disque de rayon t
        V=[(hw(Y+d) if 6.1<Y+d<102.1 else 0,math.sqrt(max(0,t*t-d*d))) for d in np.linspace(-t,t,41)]
        a,b=min(w-e for w,e in V),min(dep*w-e for w,e in V)
        if min(a,b)>1:R.append(cercle((0,0,GY-Y),a,b))
    c=solide.orienter(loft('Cavite',R,'body'))
    # la cavite contourne la bouche, creusee dans le corps : la paroi reste pleine derriere elle
    (x,y,z),(rx,ry,rz)=woinux.BOUCHE;rx,ry,rz=1.25*rx+1.5*t,ry+1.5*t,1.25*rz+1.5*t
    E=[[(x+rx*math.sin(u)*math.cos(v),y+ry*math.cos(u),z+rz*math.sin(u)*math.sin(v)) for v in np.linspace(0,TAU,48,endpoint=False)] for u in np.linspace(.05,math.pi-.05,24)]
    return solide.orienter(solide.booleen(c,solide.orienter(loft('Garde_bouche',E,'body')),'DIFFERENCE'))
def paroi_min(cav,corps):
    """Plus petite distance entre la cavite et la surface exterieure."""
    bm=bmesh.new();bm.from_mesh(corps.data);bv=BVHTree.FromBMesh(bm)
    d=min(bv.find_nearest(v.co)[3] for v in cav.data.vertices);bm.free();return d
def evider(epaisseur):
    hw,dep=woinux.construire(imp=True);k=solide.echelle();mm=1/(k*woinux.S)  # mm -> px
    o=solide.fusionner();c=cavite(hw,dep,epaisseur*mm);p=paroi_min(c,o)*k
    print(f'PAROI minimale {p:.2f} mm (visee {epaisseur})')
    if p<epaisseur*.9:sys.exit('ERREUR : paroi trop fine')
    return o,c,k,mm,hw,dep

# --- version creuse pour la resine : deux trous d'evacuation sous le corps
o,c,k,mm,hw,dep=evider(2.5);solide.booleen(o,c,'DIFFERENCE')
for x in(-3,3):solide.booleen(o,solide.orienter(loft('Trou',[cercle((x,0,z),1.6,1.6,40) for z in(0,14)],'body')),'DIFFERENCE')
finir(o,'woinux_creux',k)

# --- tirelire : fente sur la tete, ouverture conique dans le dos et bouchon
def cone(r0,r1,y0,y1,z):
    return solide.orienter(loft('Cone',[[(r*math.cos(a),y,z+r*math.sin(a)) for a in np.linspace(0,TAU,96,endpoint=False)] for r,y in((r0,y0),(r1,y1))],'body'))
o,c,k,mm,hw,dep=evider(2.6);solide.booleen(o,c,'DIFFERENCE')
solide.booleen(o,solide.orienter(solide.boite('Fente',(-15.5*mm,3-1.9*mm,75),(15.5*mm,3+1.9*mm,110))),'DIFFERENCE')
Z=47;y0,y1,r0,r1=21,40,14.6,17.0
solide.booleen(o,cone(r0,r1,y0,y1,Z),'DIFFERENCE')
finir(o,'woinux_tirelire',k)
woinux.construire(imp=True);jeu=.2*mm
b=bpy.data.objects['Corps'];solide.orienter(b);solide.booleen(b,cone(r0-jeu,r1-jeu,y0,y1,Z),'INTERSECT')
solide.booleen(b,solide.orienter(loft('Bouton',[[(3.4*math.sin(t)*math.cos(a),30.5-3.4*math.cos(t),Z+3.4*math.sin(t)*math.sin(a)) for a in np.linspace(0,TAU,40,endpoint=False)] for t in np.linspace(.08,math.pi-.08,20)],'body')),'UNION')
finir(b,'woinux_tirelire_bouchon',k,Matrix.Rotation(math.pi/2,4,'X'))
print('OK')
