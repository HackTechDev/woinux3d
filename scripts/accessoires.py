"""Accessoires de Woinux : casque gaulois, bonnet de Noel, ordinateur portable sur sa souche."""
import math
import bpy
import numpy as np
from mathutils import Matrix,Vector
import woinux
from woinux import GY,TAU,S,cr,loft,mat,obj
def courbe(c,n):
    c=np.array(c,float);u=np.linspace(0,1,len(c));return np.stack([cr(u,c[:,k],np.linspace(0,1,n)) for k in range(c.shape[1])],1)
def anneau(rx,ry,z,y=0,n=72):return [(rx*math.cos(a),y+ry*math.sin(a),z) for a in np.linspace(0,TAU,n,endpoint=False)+TAU/4]  # depart hors de l'axe Y, exige par tube()
def boule(n,c,r,m,e=(1,1,1)):
    return loft(n,[[(c[0]+e[0]*r*math.sin(t)*math.cos(a),c[1]+e[1]*r*math.sin(t)*math.sin(a),c[2]+e[2]*r*math.cos(t)) for a in np.linspace(0,TAU,32,endpoint=False)] for t in np.linspace(.06,math.pi-.06,18)],m)
def boite(n,c,d,m,rx=0,arrondi=.5):
    """Boite aux aretes arrondies, centree en c, inclinee de rx radians autour de X."""
    x,y,z=[a/2 for a in d]
    o=obj(n,[(i*x,j*y,k*z) for k in(-1,1) for i,j in((-1,-1),(1,-1),(1,1),(-1,1))],[(3,2,1,0),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)],m)
    b=o.modifiers.new('Arrondi','BEVEL');b.width=arrondi*S;b.segments=3
    bpy.context.view_layer.objects.active=o;bpy.ops.object.modifier_apply(modifier='Arrondi')
    o.data.transform(Matrix.Translation(Vector(c)*S)@Matrix.Rotation(rx,4,'X'));o.data.shade_smooth();o.data.set_sharp_from_angle(angle=.6);return o
def ranger(nom,avant):
    """Deplace les objets crees depuis `avant` dans leur propre collection."""
    c=bpy.data.collections.new(nom);woinux.sc.collection.children.link(c);L=[o for o in woinux.col.objects if o not in avant]
    for o in L:c.objects.link(o);woinux.col.objects.unlink(o)
    return L
def metal(n,h,r):
    m=mat(n,h,r,0);next(x for x in m.node_tree.nodes if x.type=='BSDF_PRINCIPLED').inputs['Metallic'].default_value=1;return m
def casque(hw,dep):
    avant=set(woinux.col.objects);M=woinux.M;M['fer']=metal('Fer','#b9bec4',.32);M['laiton']=metal('Laiton','#c99a3a',.28);M['plume']=mat('Plume','#f4f1ea',.6,0)
    B=19.6
    loft('Casque_calotte',[anneau(hw(Y)+1.3,dep*hw(Y)+1.3,GY-Y+1.1*(B-Y)/(B-6.1)) for Y in np.linspace(B,6.15,40)],'fer')
    woinux.tube('Casque_bord',anneau(hw(B)+1.3,dep*hw(B)+1.3,GY-B,n=96),[1.5]*96,'laiton',True)
    boule('Casque_pointe',(0,0,GY-6.1+2),2.6,'laiton')
    for s,sg in(('G',-1),('D',1)):
        x=hw(16)+1.2;z=GY-16.5
        for i in range(4):
            c=courbe([(x-1,1+i*.5,z-1,1.6),(x+4+2*i,1.5+i*.6,z+3-.8*i,3.1),(x+7+3.6*i,2+i*.7,z+12-3*i,3.0),(x+7+5*i,2.5+i*.8,z+24-5.5*i,.4)],26)
            woinux.tube(f'Casque_plume_{s}{i+1}',[(sg*a,b,d) for a,b,d,_ in c],c[:,3],'plume',flat=.3)
        boule('Casque_rivet_'+s,(sg*(x+.3),0,z),2.7,'laiton',(.6,1,1))
    return ranger('Casque gaulois',avant)
def bonnet(hw,dep):
    avant=set(woinux.col.objects);M=woinux.M;M['rouge']=mat('Feutre rouge','#b3161b',.85,0);M['blanc']=mat('Laine blanche','#f6f4ef',.95,0)
    B=19;c=courbe([(0,0,GY-B-1,23),(0,.5,GY-13,19.8),(1.5,1.5,GY-5,14.5),(9,2.5,GY+3,9),(19,2.5,GY+2,5.5),(27,1.5,GY-7,3)],48)
    woinux.tube('Bonnet',c[:,:3],c[:,3],'rouge',seg=48,flat=.9)
    woinux.tube('Bonnet_bord',anneau(hw(B)+.8,dep*hw(B)+.8,GY-B,n=96),[2.9]*96,'blanc',True)
    boule('Bonnet_pompon',(28,1.3,GY-10),4.6,'blanc')
    return ranger('Bonnet de Noel',avant)
def portable():
    """Portable pose sur une souche, devant Woinux assis ; l'ecran est tourne vers lui."""
    avant=set(woinux.col.objects);M=woinux.M;M['alu']=metal('Aluminium','#aeb4ba',.35);M['touches']=mat('Touches','#22262b',.5,.2);M['bois']=mat('Bois','#a9835a',.8,0);M['ecorce']=mat('Ecorce','#4a3424',.9,0)
    M['ecran']=mat('Ecran','#7fd0ff',.2,.5);p=next(x for x in M['ecran'].node_tree.nodes if x.type=='BSDF_PRINCIPLED');p.inputs['Emission Color'].default_value=woinux.lin('#7fd0ff');p.inputs['Emission Strength'].default_value=1.5
    Y,H=-49,17
    def tronc(z,k):return [((13+.7*math.sin(7*a)+.4*math.sin(13*a))*k*math.cos(a),Y+(11+.6*math.sin(7*a))*k*math.sin(a),z) for a in np.linspace(0,TAU,96,endpoint=False)]
    loft('Souche',[tronc(0,1.12),tronc(3,1.03),tronc(H-1,1),tronc(H-.6,.985)],'ecorce');loft('Souche_coupe',[tronc(H-.8,.95),tronc(H,.93)],'bois')
    boite('Portable_base',(0,Y,H+.7),(29,19,1.3),'alu');boite('Portable_clavier',(0,Y+2,H+1.36),(25,10,.3),'touches',arrondi=.12)
    a=math.radians(18);h=19;c=(0,Y-9.3-h/2*math.sin(a),H+1.3+h/2*math.cos(a))
    boite('Portable_ecran',c,(29,1,h),'alu',a)
    n=Vector((0,math.cos(a),math.sin(a)));boite('Portable_dalle',Vector(c)+n*.5,(26.5,.2,h-2.5),'ecran',a,.08)
    for nom,x,z,r,e,m,d in(('Logo',0,.5,3.6,(1,.12,.62),'snout',.5),('Logo_narine_1',-1.2,.5,.7,(.8,.35,1),'rim',.85),('Logo_narine_2',1.2,.5,.7,(.8,.35,1),'rim',.85)):
        o=boule('Portable_'+nom,(0,0,0),r,m,e);o.data.transform(Matrix.Translation((Vector(c)-n*d+Vector((x,0,z)))*S)@Matrix.Rotation(a,4,'X'))
    return ranger('Portable',avant)
