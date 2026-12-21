"""Genere woinux2_spectacle.blend : 20 s ou Woinux marche, salue, saute, tourne et danse (24 images/s).

La pose de chaque image est calculee par etat(f), puis enregistree en cles.
"""
import math,os,sys
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import bpy
from mathutils import Vector
import woinux,studio,rig
from rig import rampe
# debut de chaque numero (en images)
MARCHE,PIVOT,SALUT,SAUTS,PIROUETTE,DANSE,FINAL,FIN=1,91,104,146,202,250,442,480
PAS=.17;CYCLE=18;TEMPS=12  # demi-pas, duree d'un cycle de marche, un temps de danse (120 bpm)
def sin(t):return math.sin(2*math.pi*t)
def cos(t):return math.cos(2*math.pi*t)
def fenetre(f,a,b,w=6):return rampe(a,a+w,f)*(1-rampe(b-w,b,f))
class Pose:
    def __init__(s):s.rot={n:[0,0,0] for n in rig.OS};s.loc={n:[0,0,0] for n in rig.OS};s.k=1;s.lid=0
    def r(s,n,x=0,y=0,z=0):s.rot[n]=[a+b for a,b in zip(s.rot[n],(x,y,z))]
    def l(s,n,x=0,y=0,z=0):s.loc[n]=[a+b for a,b in zip(s.loc[n],(x,y,z))]
    def bras(s,g,d,mg=0,md=0):  # degres vers le haut
        s.r('aileron_G',y=g);s.r('aileron_D',y=-d);s.r('main_G',y=mg);s.r('main_D',y=-md)
    def pied(s,c,rx=0,y=0,z=0,rz=0):
        """Incline un pied sans que sa semelle traverse le sol."""
        a=math.radians(rx);bas=min(v*math.sin(a)-.06*math.cos(a)+.06 for v in(-.68,.08))
        s.r('pied_'+c,x=rx,z=rz);s.l('pied_'+c,0,y,z-bas)
def saut(p,f,a,h,tours=0):
    """Saut de 28 images : elan, vol, reception amortie."""
    t=f-a
    if not 0<=t<28:return
    p.k*=1-.2*fenetre(t,0,9,4)+.1*fenetre(t,7,14,3)-.22*fenetre(t,20,28,3)
    v=max(0,min(1,(t-8)/13));p.l('racine',z=4*h*v*(1-v))
    if tours:p.r('racine',z=360*tours*rampe(0,1,v))
    e=fenetre(t,6,24,5);el=fenetre(t,0,9,4);p.bras(58*e-22*el,58*e-22*el,10*e,10*e)
    if 0<v<1:
        q=math.sin(math.pi*v)
        for c in 'GD':p.r('pied_'+c,x=24*q);p.l('pied_'+c,z=-.02*q)
    p.r('tete',x=-7*e+6*el)
    # la queue traine : basse en montant, relevee en retombant
    p.r('queue',y=24*rampe(.35,.95,v)*(1-rampe(20,28,t))-7*fenetre(t,7,16,4));p.r('queue_bout',y=-22*fenetre(t,8,17,4)+20*fenetre(t,16,28,5))
def etat(f):
    p=Pose()
    # 1. entree en marchant de profil, puis pivot face au public
    if f<PIVOT:
        t=(f-MARCHE)/CYCLE;p.l('racine',x=-4*PAS*(PIVOT-f)/CYCLE)
        for c,d in(('D',0),('G',.5)):
            u=(t+d)%1
            if u<.5:y=-PAS+4*PAS*u;z=0;x=-12*(1-rampe(0,.12,u))+14*rampe(.36,.5,u)  # appui : pose du talon, deroule
            else:w=(u-.5)*2;y=PAS-2*PAS*rampe(0,1,w);z=.13*math.sin(math.pi*w);x=14-26*rampe(0,.8,w)
            p.pied(c,x,y,z)
        p.r('corps',4,6*sin(t),4*cos(t));p.l('corps',x=.03*sin(t),z=.025*abs(sin(t)));p.r('tete',-3,-5*sin(t),-3*cos(t))
        p.bras(12*sin(2*t),12*sin(2*t));p.r('aileron_G',z=-22*cos(t));p.r('aileron_D',z=-22*cos(t));p.r('queue',y=4+9*sin(2*t),z=-14+14*sin(t));p.r('queue_bout',y=20*sin(2*t-.2))
    p.r('racine',z=90*(1-rampe(PIVOT-3,SALUT-2,f)))
    e=fenetre(f,PIVOT-2,SALUT,4)
    if PIVOT<=f<SALUT:
        d=1-rampe(PIVOT,PIVOT+9,f)  # prolonge en douceur la derniere pose de la marche
        for c,k,x in(('D',-1,-12),('G',1,14)):p.pied(c,x*d,k*PAS*d,.07*e*max(0,sin((f-PIVOT)/8+(k+1)/4)))
        p.r('corps',4*d,z=4*d);p.r('tete',-3*d,z=-3*d);p.r('aileron_G',z=-22*d);p.r('aileron_D',z=-22*d);p.r('queue',y=4*d,z=-14*d);p.r('queue_bout',y=20*sin(-.2)*d)
    # 2. salut
    e=fenetre(f,SALUT,SAUTS,8);t=(f-SALUT)/14
    p.bras((44+18*sin(t))*e,-10*e,14*sin(t-.12)*e);p.r('tete',y=-7*e,x=2*e*sin(t));p.r('corps',y=3*e);w=(f-SALUT)/11  # la queue fretille
    p.r('queue',y=e*(6+12*sin(w)),z=-5*e*(1-cos(w)));p.r('queue_bout',y=32*e*sin(w-.18))
    # 3. deux sauts, le second plus haut
    saut(p,f,SAUTS,.42);saut(p,f,SAUTS+28,.68)
    # 4. pirouette : deux tours sur un pied
    e=fenetre(f,PIROUETTE,DANSE,9);u=rampe(PIROUETTE+6,DANSE-7,f);p.r('racine',z=720*u)
    p.bras(24*e,24*e,8*e,8*e);p.k*=1+.05*e-.14*fenetre(f,PIROUETTE,PIROUETTE+10,4)-.14*fenetre(f,DANSE-9,DANSE,4)
    if e>0:p.pied('G',16*e,-.02*e,.17*e)
    p.r('corps',y=4*e);p.r('tete',x=-5*e);p.r('queue',y=16*e,z=-50*e);p.r('queue_bout',y=-38*e)  # la rotation ecarte la queue
    # 5. danse, sur un temps de 12 images
    b=(f-DANSE)/TEMPS
    if 0<=b<16:
        e=fenetre(f,DANSE,FINAL,6);rebond=abs(sin(b/2));p.k*=1-.075*e*(1-rebond)
        a=fenetre(b,0,8,.6)       # balancement et tapes du pied
        s=sin(b/4);p.r('corps',y=9*a*s,z=6*a*s);p.l('corps',x=.09*a*s);p.r('tete',y=-13*a*s,z=8*a*sin(b/4+.1))
        p.bras(a*(18+38*s),a*(18-38*s),12*a*sin(b/2),-12*a*sin(b/2))
        for c,k in(('D',-1),('G',1)):p.pied(c,-20*a*max(0,k*s)*abs(sin(b)),rz=0)
        a=fenetre(b,8,12,.5)      # disco : un bras au ciel, puis l'autre
        s=max(-1,min(1,2.2*cos(b/2)));p.r('corps',z=20*a*s,y=5*a*s);p.r('tete',z=-10*a*s,x=-5*a,y=-8*a*s)
        p.bras(a*(18+44*s),a*(18-44*s),a*10*s,-a*10*s);p.l('corps',x=.05*a*s)
        if a>0:
            for c,k in(('D',1),('G',-1)):p.pied(c,14*a*max(0,k*s))
        a=fenetre(b,12,16,.4);q=min(3,max(0,math.floor(b-12)));v=min(1,max(0,b-12-q))  # quarts de tour sautes
        if b>=12:
            h=max(0,min(1,(v-.2)/.6));p.r('racine',z=90*(q+rampe(0,1,h)));p.l('racine',z=.9*a*h*(1-h))
            p.bras(a*(10+48*math.sin(math.pi*h)),a*(10+48*math.sin(math.pi*h)));p.r('tete',y=9*a*(-1)**q*math.sin(math.pi*v))
        p.l('corps',z=.012*e);w=fenetre(b,8,12,1)       # disco : la queue bat d'un cote a l'autre, du cote du bras leve
        g=.5*(1-cos(b/2-.04))*w  # 0 a gauche, 1 a droite
        p.r('queue',y=e*(8+12*sin(b/2)*(1-g)),z=-5*e*(1-w)*(1-cos(b/2))-162*g);p.l('queue',y=.2*g)
        p.r('queue_bout',y=32*e*(1-.6*w)*sin(b/2-.15))
    # 6. dernier saut avec un tour, puis pose finale et clin d'oeil
    saut(p,f,FINAL,.6,1)
    e=rampe(FINAL+20,FINAL+30,f);p.bras(50*e,50*e,8*e,8*e);p.r('tete',y=-8*e,x=-3*e);p.r('corps',y=3*e)
    for c,k in(('G',-1),('D',1)):p.r('pied_'+c,z=12*k*e)
    w=(f-FINAL-20)/11;p.r('queue',y=e*(8+12*sin(w)),z=-5*e*(1-cos(w)));p.r('queue_bout',y=32*e*sin(w-.18))
    for g in(60,99,128,196,246,300,350,398):p.lid=max(p.lid,fenetre(f,g,g+8,3))
    return p,fenetre(f,FIN-14,FIN-3,3)
def animer(arm,L):
    A=rig.Action('Spectacle',[arm]+L);corps=arm.pose.bones
    for f in range(1,FIN+1):
        p,clin=etat(f);l=1/math.sqrt(p.k)
        for n in rig.OS:rig.poser(arm,n,p.rot[n],p.loc[n],(l,p.k,l) if n=='corps' else (1,1,1),f)
        rig.fermer(L[:1],max(p.lid,clin),f);rig.fermer(L[1:],p.lid,f)
    return A
if __name__=='__main__':
    woinux.construire();arm,L=rig.creer();animer(arm,L)
    cam=studio.installer((-.6,-9.6,1.9));cam.data.lens=76;studio.viser(cam,Vector((0,0,1.25)))
    sc=woinux.sc;sc.frame_start,sc.frame_end,sc.render.fps=1,FIN,24
    for n,f in(('Marche',MARCHE),('Salut',SALUT),('Sauts',SAUTS),('Pirouette',PIROUETTE),('Danse',DANSE),('Final',FINAL)):sc.timeline_markers.new(n,frame=f)
    sc.render.engine='BLENDER_EEVEE';sc.eevee.taa_render_samples=8;sc.eevee.use_raytracing=False
    sc.render.resolution_x,sc.render.resolution_y=640,480;sc.frame_set(1);sc.render.filepath='//woinux_spectacle_'
    son=os.path.join(woinux.RACINE,'sons','woinux_spectacle.ogg')
    if os.path.exists(son):  # lu avec l'animation, et resynchronise si l'ordinateur ralentit
        st=sc.sequence_editor_create().strips.new_sound('Bande-son',son,1,1);sc.sync_mode='AUDIO_SYNC'
        st.sound.pack();sc.render.use_sequencer=False
    bpy.context.preferences.filepaths.save_version=0
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(woinux.sortie(),'woinux2_spectacle.blend'),compress=True)
