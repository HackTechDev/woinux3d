"""Exporte godot/woinux.glb (le personnage articule et toutes ses animations) et copie la bande-son pour le projet Godot.

Animations a 24 images/s : Repos, Saluer, Marcher (anime.py), Spectacle (spectacle.py)
et celles du jeu, sur place (la physique de Godot deplace Woinux) : Sauter, Renifler, Assis,
Lire, Eclabousser et Fouiller, et quand on le laisse : Gratter, Ebrouer, Bailler et Dormir ;
Rouler (bain de boue), Glisser (sur le ventre, dans la neige), et les reactions Sursauter, Rire et Frissonner.
Les tenues (Arch Linux, FreeBSD, NetHack : vetement et coiffe), le casque gaulois et le bonnet de Noel
sont exportes avec lui, chacun en un maillage Tenue_*, deforme par le squelette ; Godot les cache.
"""
import math,os,shutil,sys
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import bpy
import woinux,rig,anime,spectacle
from spectacle import Pose,fenetre
from math import sin,pi
# Saut du jeu : elan 0-6, vol 6-25 (0,79 s, que Godot fait durer autant), reception 25-32.
# Il reprend le saut du Spectacle (elan 0-8, vol 8-21, reception 21-28), etire, et sans hauteur.
SAUT=((0,0),(6,8),(25,21),(32,28))
def animation(arm,L,nom,fin,etat):
    """Cree une animation sur place de fin images ; etat(f) donne la Pose de l'image f."""
    A=rig.Action(nom,[arm]+L)
    for f in range(1,fin+1):
        p=etat(f);l=1/math.sqrt(p.k)
        for n in rig.OS:rig.poser(arm,n,p.rot[n],p.loc[n],(l,p.k,l) if n=='corps' else (1,1,1),f)
        rig.fermer(L,p.lid,f)
    A.ranger(fin)
def sauter(f):
    t=f-1;p=Pose()
    for (a,x),(b,y) in zip(SAUT,SAUT[1:]):
        if a<=t<=b:spectacle.saut(p,x+(y-x)*(t-a)/(b-a)-1e-6*(t==b==SAUT[-1][0]),0,0);break
    return p
def tenues(forme,arm):
    """Habille Woinux de chaque tenue, puis regroupe les pieces : Tenue_<nom>_Vetement, Tenue_<nom>_Coiffe..."""
    import tenue,accessoires,tenue_arch,tenue_freebsd,tenue_nethack
    def regrouper(nom,objets):
        bpy.ops.object.select_all(action='DESELECT')
        for o in objets:o.select_set(True)
        bpy.context.view_layer.objects.active=objets[0];bpy.ops.object.join();o=bpy.context.view_layer.objects.active
        o.name=o.data.name='Tenue_'+nom;o.parent=arm;return o
    def prefixer(nom,avant):
        for m in set(bpy.data.materials)-avant:m.name=nom+' '+m.name.split('.')[0]
    for nom,court,tissu,ourlet,logo,coiffe in(('Arch Linux','Arch','#1793d1','#0f6fa3',tenue_arch.logo,lambda hw,dep:tenue.casquette(hw,dep,tenue_arch.logo)),
            ('FreeBSD','FreeBSD','#ab2b28','#7d1d1b',tenue_freebsd.logo,tenue_freebsd.coiffe),('NetHack','NetHack','#e3d3a6','#7a5a2e',tenue_nethack.logo,tenue_nethack.casque)):
        avant=set(woinux.col.objects)|{o for c in bpy.data.collections for o in c.objects};mats=set(bpy.data.materials)
        tenue.habiller(*forme,arm,nom,tissu,ourlet,logo,coiffe)
        O=[o for c in bpy.data.collections for o in c.objects if o not in avant and o.type=='MESH']
        V=[o for o in O if o.name.startswith(('Tshirt','Manche','Logo_devant','Logo_dos'))]
        regrouper(court+'_Vetement',V);regrouper(court+'_Coiffe',[o for o in O if o not in V]);prefixer(court,mats)
    for nom,fn in(('Casque_gaulois',accessoires.casque),('Bonnet_Noel',accessoires.bonnet)):
        mats=set(bpy.data.materials);O=fn(*forme)
        for o in O:rig.attacher(o,arm,lambda n,v:{'tete':1})
        regrouper(nom,O);prefixer(nom.split('_')[0],mats)
def renifler(f):
    """2 s : il baisse le groin vers le sol, renifle par petites secousses et remue la queue."""
    p=Pose();e=fenetre(f,1,49,10);r=sin(f*2*pi/5)*fenetre(f,12,40,4)
    p.r('corps',x=12*e);p.r('tete',x=20*e+3*r,z=2*r);p.k*=1-.03*e
    p.bras(-10*e,-10*e);p.r('queue',y=10*sin(f*2*pi/12)*e);p.r('queue_bout',y=22*sin(f*2*pi/12-.6)*e)
    p.lid=.35*e;return p
def assis(f):
    """2 s en boucle : assis, les pieds pendants devant lui, il respire et balance les pieds."""
    p=Pose();b=sin(f*2*pi/48)
    p.l('corps',z=-.12);p.r('corps',x=-6);p.k*=1+.012*b
    for c,k in(('G',1),('D',-1)):p.pied(c,-30+8*sin(f*2*pi/48+k*1.2),-.24,.05)
    p.bras(-14+3*b,-14+3*b,8,8);p.r('tete',x=-3,z=4*sin(f*2*pi/48))
    p.r('queue',y=6*b);p.lid=.15;return p
def lire(f):
    """3 s : il leve les yeux vers le panneau, se gratte le menton et hoche la tete."""
    p=Pose();e=fenetre(f,1,73,10);h=sin(f*2*pi/24)*fenetre(f,40,70,6)
    p.r('tete',x=-14*e+5*h,z=8*e);p.r('corps',x=-4*e)
    p.bras(-8*e,46*e,0,30*e+10*sin(f*2*pi/10)*fenetre(f,12,38,4))
    p.r('queue',y=8*e*sin(f*2*pi/36));return p
def eclabousser(f):
    """2 s : penche au-dessus de l'eau, il tape la surface de ses ailerons, l'un apres l'autre."""
    p=Pose();e=fenetre(f,1,49,8);t=f*2*pi/12
    p.r('corps',x=10*e);p.r('tete',x=8*e,z=4*sin(t)*e);p.k*=1-.04*e
    p.bras(e*(10+30*sin(t)),e*(10-30*sin(t)),e*20*sin(t),-e*20*sin(t))
    p.r('queue',y=16*sin(2*t)*e);p.lid=.25*e*(1+sin(t))/2;return p
def fouiller(f):
    """2 s : groin au sol, il fouille la terre de droite a gauche par a-coups, la queue en l'air."""
    p=Pose();e=fenetre(f,1,49,9);r=fenetre(f,10,42,4);t=f*2*pi/8
    p.r('corps',x=24*e);p.r('tete',x=22*e+5*r*sin(2*t),z=12*r*sin(t));p.l('corps',z=-.04*e);p.k*=1-.05*e
    p.bras(-18*e+6*r*sin(t),-18*e-6*r*sin(t));p.r('queue',y=22*e+8*r*sin(2*t));p.r('queue_bout',y=18*r*sin(2*t-.7))
    p.lid=.4*r*(.5+.5*sin(t));return p
def gratter(f):
    """2 s : penche de cote, il se gratte le ventre du bout de l'aileron, une patte levee, l'air ravi
    (les ailerons, courts, n'atteignent pas la tete)."""
    p=Pose();e=fenetre(f,1,49,9);r=fenetre(f,10,41,4);t=f*2*pi/5
    p.r('corps',y=7*e);p.r('tete',y=12*e,x=10*e,z=-10*e)
    p.bras(-6*e,22*e+8*r*sin(t),0,30*e+18*r*sin(t));p.r('aileron_D',z=-58*e+10*r*sin(t))
    p.pied('D',14*r*(.6+.4*sin(t)),0,.03*r)
    p.r('queue',y=14*r*sin(t/2));p.r('queue_bout',y=16*r*sin(t/2-.6));p.lid=.65*r;return p
def ebrouer(f):
    """1,5 s : il se secoue de la tete a la queue comme un chien mouille."""
    p=Pose();e=fenetre(f,1,37,6);s=sin(f*2*pi/4.5)
    p.r('corps',z=11*s*e);p.r('tete',z=-20*s*e,y=7*s*e);p.k*=1+.03*e*sin(f*2*pi/2.25)
    p.bras(22*e+16*s*e,22*e-16*s*e,10*s*e,-10*s*e)
    p.r('queue',y=26*s*e);p.r('queue_bout',y=30*sin(f*2*pi/4.5-.8)*e);p.lid=.75*e;return p
def bailler(f):
    """2,5 s : il s'etire, la tete en arriere et les ailerons en l'air, les yeux fermes, puis se tasse."""
    p=Pose();w=fenetre(f,10,50,12)
    p.r('tete',x=-22*w,y=4*sin(f*2*pi/30)*w);p.r('corps',x=-6*w);p.k*=1+.06*w-.03*fenetre(f,46,61,6)
    p.bras(72*w,72*w,24*w,24*w);p.r('queue',y=14*w);p.r('queue_bout',y=-10*w);p.lid=min(1,1.3*w);return p
def dormir(f):
    """3 s en boucle : assis, la tete tombee sur le ventre, il dort et respire lentement."""
    p=Pose();b=sin(f*2*pi/72)
    p.l('corps',z=-.12);p.r('corps',x=4);p.k*=1+.022*b
    for c in 'GD':p.pied(c,-30,-.24,.05)
    p.bras(-20,-20,4,4);p.r('tete',x=24+3*b,y=6);p.r('queue',y=-4+2*b)
    p.lid=.985+.015*b;return p  # une piste constante serait retiree de l'export : les paupieres resteraient ouvertes
def rouler(f):
    """3 s en boucle : assis puis renverse en arriere dans la boue, il se roule d'un flanc a l'autre
    en battant des pieds et des ailerons, les yeux mi-clos de plaisir."""
    p=Pose();t=f*2*pi/36;s=sin(t)
    p.l('corps',z=-.16);p.r('corps',x=-28,y=34*s);p.k*=1+.02*sin(2*t)
    for c,k in(('G',1),('D',-1)):p.pied(c,-42+18*sin(2*t+k),-.22,.12+.06*sin(2*t+k))
    p.bras(34+22*s,34-22*s,18*s,-18*s);p.r('tete',x=-10,z=-14*s,y=8*s)
    p.r('queue',y=20*sin(2*t));p.r('queue_bout',y=24*sin(2*t-.7));p.lid=.55+.02*s;return p
def glisser(f):
    """2 s en boucle : a plat ventre comme un manchot sur la banquise, ailerons colles en arriere,
    pieds leves derriere lui, la tete relevee pour voir devant."""
    p=Pose();t=f*2*pi/48;s=sin(t)
    p.l('corps',z=-.34,y=.18);p.r('corps',x=68+2*s,z=3*s)
    for c,k in(('G',1),('D',-1)):p.pied(c,55+6*sin(t+k),.36,.42)
    p.bras(-34,-34,-10,-10);p.r('tete',x=-62+3*s);p.r('queue',y=8*s);p.lid=.1+.02*s;return p
def sursauter(f):
    """1 s : surpris, il bondit sur place, les ailerons en l'air et la tete en arriere, puis se reprend."""
    p=Pose();e=fenetre(f,1,25,3);h=fenetre(f,2,12,3)
    p.l('corps',z=.14*h);p.k*=1+.06*h-.05*fenetre(f,12,20,3);p.r('tete',x=-14*e);p.r('corps',x=-5*e)
    p.bras(70*h+20*e,70*h+20*e,20*e,20*e);p.r('queue',y=30*e);p.r('queue_bout',y=-20*e);p.lid=.02*(1-e);return p
def rire(f):
    """2 s : il rit, la tete en arriere, le ventre secoue, les ailerons sur le ventre, les yeux plisses."""
    p=Pose();e=fenetre(f,1,49,8);t=f*2*pi/6
    p.r('tete',x=-16*e+4*e*sin(t));p.r('corps',x=-6*e);p.k*=1+.035*e*sin(t)
    p.bras(-4*e,-4*e,34*e,34*e);p.r('queue',y=18*e*sin(t/2));p.lid=.7*e;return p
def frissonner(f):
    """2 s en boucle : il grelotte, recroqueville, les ailerons serres contre le ventre, la tete basse."""
    p=Pose();g=sin(f*2*pi/3)
    p.r('corps',z=3*g,x=6);p.k*=1-.03+.008*g;p.r('tete',x=10,z=-4*g)
    p.bras(-26,-26,40+4*g,40-4*g);p.r('queue',y=-10+4*g);p.lid=.3+.02*g;return p
if __name__=='__main__':
    forme=woinux.construire();arm,L=rig.creer();tenues(forme,arm);anime.animer(arm,L)
    spectacle.animer(arm,L).ranger(spectacle.FIN)
    animation(arm,L,'Sauter',SAUT[-1][0]+1,sauter)
    for nom,fin,etat in(('Renifler',49,renifler),('Assis',49,assis),('Lire',73,lire),('Eclabousser',49,eclabousser),('Fouiller',49,fouiller),
            ('Gratter',49,gratter),('Ebrouer',37,ebrouer),('Bailler',61,bailler),('Dormir',73,dormir),
            ('Rouler',73,rouler),('Glisser',49,glisser),('Sursauter',25,sursauter),('Rire',49,rire),('Frissonner',49,frissonner)):
        animation(arm,L,nom,fin,etat)
    for o in[arm]+L:o.animation_data.action=None
    for n in rig.OS:rig.poser(arm,n)
    rig.fermer(L,0);woinux.sc.render.fps=24
    d=os.path.join(woinux.sortie(),'godot');os.makedirs(d,exist_ok=True)
    shutil.copy(os.path.join(woinux.RACINE,'sons','woinux_spectacle.ogg'),d)
    # seuls des modificateurs Armature restent : sans export_apply, les cles de forme (bouche Fermee) sont exportees
    bpy.ops.export_scene.gltf(filepath=os.path.join(d,'woinux.glb'),export_format='GLB',export_animation_mode='NLA_TRACKS',
        export_anim_slide_to_zero=True,export_force_sampling=True,export_frame_step=1,export_optimize_animation_size=True,
        export_def_bones=True,export_apply=False,export_yup=True,export_cameras=False,export_lights=False)
