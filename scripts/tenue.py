"""Tenue de distribution : t-shirt a logo, couvre-chef, bulle de dialogue et boucle animee de 4 s.

Chaque distribution a son script (tenue_arch.py, tenue_freebsd.py) qui appelle generer().
"""
import math,os,sys
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import bpy
import numpy as np
from mathutils import Vector
import woinux,studio,rig,accessoires
from accessoires import anneau,boule
from rig import rampe
from spectacle import Pose,fenetre,saut,sin
from woinux import CX,GY,S,TAU,loft,obj
FIN=96
def caler(P,cx,cy,h):
    """Polygone P (en px SVG, y vers le bas) centre en (cx,cy) et haut de h px."""
    P=np.asarray(P,float);a,b=P.min(0),P.max(0);return (P-(a+b)/2)*h/(b[1]-a[1])+[cx,cy]
def habiller(hw,dep,arm,nom,tissu,ourlet,logo,coiffe):
    """logo(nom,cx,cy,h,miroir,f) pose l'embleme sur la surface f ; coiffe(hw,dep) cree le couvre-chef."""
    avant=set(woinux.col.objects);M=woinux.M;mat=woinux.mat
    M['tissu']=mat('Tissu '+nom,tissu,.75,0);M['ourlet']=mat('Ourlet',ourlet,.75,0);M['logo']=mat('Logo','#ffffff',.5,0)
    # t-shirt : encolure basse devant, sous le groin, et plus haute sur les cotes et derriere
    E=2.1;n=96;A=np.linspace(0,TAU,n,endpoint=False)+TAU/4
    def col(a):return 56.5-9.5*(1 if math.sin(a)>0 else rampe(.6,.95,abs(math.cos(a))))
    def point(a,Y,e):w=hw(Y);return ((w+e)*math.cos(a),(dep*w+e)*math.sin(a),GY-Y)
    B=83.5;R=[[point(a,col(a)+(B-col(a))*t,E) for a in A] for t in np.linspace(0,1,44)]
    loft('Tshirt',R,'tissu')
    woinux.tube('Tshirt_col',R[0],[1.05]*n,'ourlet',True);woinux.tube('Tshirt_bas',R[-1],[1.05]*n,'ourlet',True)
    for s in 'GD':  # manches : la surface de l'aileron, gonflee
        V=[v.co/S for v in bpy.data.objects['Aileron_'+s].data.vertices];R2=[]
        for i in range(48):
            r=V[i*32:i*32+32];c=sum(r,Vector())/32
            if 29<abs(c.x)<40.5:R2.append([tuple(p+(p-c).normalized()*1.15) for p in r])
        loft('Manche_'+s,R2,'tissu');woinux.tube('Manche_bord_'+s,R2[-1],[.85]*32,'ourlet',True)
    def devant(X,Y):w=hw(Y);return -(dep*w+E)*math.sqrt(max(0,1-((X-CX)/(w+E))**2))
    logo('Logo_devant',CX,69.5,20,False,devant);logo('Logo_dos',CX,65,24,True,lambda X,Y:-devant(X,Y))
    coiffe(hw,dep)
    O=accessoires.ranger('Tenue '+nom,avant)
    def poids(nom,v):
        if nom.startswith('Manche'):return rig.poids('Aileron_'+nom[-1],v)
        return rig.poids('Corps',v) if nom.startswith(('Tshirt','Logo_d')) else {'tete':1}
    for o in O:rig.attacher(o,arm,poids)
def casquette(hw,dep,logo):
    """Casquette dans les couleurs du t-shirt, logo(nom,cx,cy,h,miroir,f) sur le devant."""
    def w(Y):return hw(min(102,Y+1.3))+1.5
    B=20.8;loft('Casquette',[anneau(w(Y),dep*w(Y),GY-Y) for Y in np.linspace(B,4.9,44)],'tissu')
    woinux.tube('Casquette_bord',anneau(w(B),dep*w(B),GY-B,n=96),[.8]*96,'ourlet',True);boule('Casquette_bouton',(0,0,GY-4.7),1.5,'ourlet',(1,1,.6))
    F=[]
    for k in np.linspace(0,1,14):   # visiere : bandes d'avant en arriere, epaisses de 1 px
        T=np.linspace(-1,1,40);W=(w(B)-2.5)
        haut=[(W*t*(1-.1*k*k),-dep*w(B)*math.sqrt(1-(W*t/w(B))**2)+.8-15*k*math.sqrt(1-t*t*.999),GY-B+.5-2.4*k*k-1.6*t*t*k) for t in T]
        F.append(haut+[(x,y,z-1) for x,y,z in reversed(haut)])
    loft('Casquette_visiere',F,'ourlet')
    logo('Logo_casquette',CX,14.2,8.5,False,lambda X,Y:-dep*math.sqrt(max(0,w(Y)**2-(X-CX)**2)))
def bulle(lignes,encre):
    """Bulle de dialogue face a la camera ; son origine est la pointe, pour la faire surgir de Woinux."""
    c=bpy.data.collections.new('Bulle');woinux.sc.collection.children.link(c);M=woinux.M
    def neon(n,h,f):
        m=woinux.mat(n,h,.6,0);b=next(x for x in m.node_tree.nodes if x.type=='BSDF_PRINCIPLED').inputs
        b['Emission Color'].default_value=woinux.lin(h);b['Emission Strength'].default_value=f;return m
    M['bulle']=neon('Bulle','#ffffff',.55);encre=neon('Encre',encre,.1)
    a,b=30,13.5;q=.32;C=(31,24)
    def r(e,y):return [(C[0]+(a+e)*math.copysign(abs(math.cos(t))**q,math.cos(t)),y,C[1]+(b+e)*math.copysign(abs(math.sin(t))**q,math.sin(t))) for t in np.linspace(0,TAU,96,endpoint=False)]
    p=loft('Bulle',[r(-.7,-1),r(0,-.4),r(0,.4),r(-.7,1)],'bulle')
    g=obj('Bulle_pointe',[(x,y,z) for y in(-.95,.95) for x,z in((0,0),(9,12.5),(19,12.5))],[(0,1,2),(3,5,4),(0,3,4,1),(1,4,5,2),(2,5,3,0)],'bulle')
    o=bpy.data.objects.new('Bulle_ancre',None);c.objects.link(o);o.empty_display_size=.1
    for i,(txt,z,h) in enumerate(zip(lignes,(28.3,17.6),(11.5,11.5))):
        t=bpy.data.curves.new('Texte_%d'%i,'FONT');t.body=txt;t.size=h*S;t.align_x='CENTER';t.align_y='CENTER';t.extrude=.004;t.offset=.003;t.materials.append(encre)
        x=bpy.data.objects.new('Texte_%d'%i,t);c.objects.link(x);x.parent=o;x.location=(C[0]*S,-.026,z*S);x.rotation_euler.x=math.pi/2
    for x in(p,g):c.objects.link(x);woinux.col.objects.unlink(x);x.parent=o
    return o
def etat(f):
    """Pose de l'image f ; la boucle se referme a FIN+1."""
    p=Pose();t=(f-1)/FIN
    saut(p,f,3,.42,1)
    e=fenetre(f,30,92,8)      # fier de sa tenue : il bombe le torse et se balance
    p.r('corps',x=-6*e,y=4*e*sin(4*t));p.r('tete',x=-3*e,y=-7*e*sin(4*t-.05),z=5*e*sin(2*t));p.k*=1+.03*e+.012*sin(8*t)
    p.bras(-14*e+6*e*sin(8*t),30*e+16*e*sin(8*t),0,10*e*sin(8*t-.1))
    p.r('queue',y=8+12*sin(8*t),z=-4);p.r('queue_bout',y=30*sin(8*t-.15))
    p.lid=fenetre(f,86,94,3);return p,fenetre(f,54,68,3)
def echelle(f):
    """Bulle : surgit avec un leger rebond, puis se referme."""
    u=(f-36)/9;a=0 if u<=0 else 1-math.exp(-3.2*u)*math.cos(4.2*u);return max(.001,a*(1-rampe(82,88,f)))
def generer(nom,fichier,tissu,ourlet,logo,coiffe,lignes,encre):
    forme=woinux.construire();arm,L=rig.creer();habiller(*forme,arm,nom,tissu,ourlet,logo,coiffe);b=bulle(lignes,encre);A=rig.Action(nom,[arm]+L)
    b.location=(.62,-.35,1.42)
    for f in range(1,FIN+2):
        p,clin=etat(f);l=1/math.sqrt(p.k)
        for n in rig.OS:rig.poser(arm,n,p.rot[n],p.loc[n],(l,p.k,l) if n=='corps' else (1,1,1),f)
        rig.fermer(L[:1],max(p.lid,clin),f);rig.fermer(L[1:],p.lid,f)
        b.scale=(echelle(f),)*3;b.keyframe_insert('scale',frame=f)
    cam=studio.installer((.45,-9.6,1.75));cam.data.lens=88;studio.viser(cam,Vector((.45,0,1.2)))
    sc=woinux.sc;sc.frame_start,sc.frame_end,sc.frame_step,sc.render.fps=1,FIN,2,24  # une image sur deux pour le GIF
    sc.render.engine='BLENDER_EEVEE';sc.eevee.taa_render_samples=16;sc.eevee.use_raytracing=False
    sc.render.resolution_x,sc.render.resolution_y=480,360;sc.frame_set(1);sc.render.filepath='//%s_'%fichier
    bpy.context.preferences.filepaths.save_version=0
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(woinux.sortie(),fichier.replace('woinux','woinux2')+'.blend'),compress=True)
