"""Genere woinux2_anime.blend : squelette, paupieres et animations Repos, Saluer et Marcher (24 images/s)."""
import math,os,sys
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import bpy
import woinux,studio,rig
from rig import poser
FIN={'Repos':97,'Saluer':73,'Marcher':25}
def cligner(L,f):
    for d,t in((0,0),(2,.55),(4,1),(5,1),(8,0)):rig.fermer(L,t,f+d)
def animer(arm,L):
    """Cree les trois animations et renvoie {nom: Action}."""
    A={}
    def neutre():
        for n in rig.OS:poser(arm,n)
        rig.fermer(L,0)
    def debut(n):
        neutre();A[n]=rig.Action(n,[arm]+L);rig.fermer(L,0,1)
        for b in rig.OS:poser(arm,b,f=1);poser(arm,b,f=FIN[n])
    debut('Repos')
    for f in range(1,98,24):
        poser(arm,'corps',ech=(1,1,1),f=f)
        for s,k in(('G',1),('D',-1)):poser(arm,'aileron_'+s,(0,0,0),f=f)
        if f<97:
            poser(arm,'corps',ech=(1.008,1.02,1.008),f=f+12)  # l'axe Y de l'os est vertical
            for s,k in(('G',1),('D',-1)):poser(arm,'aileron_'+s,(0,5*k,0),f=f+12)
    for f,a,b in((1,0,0),(25,4,8),(49,0,0),(73,-4,-8),(97,0,0)):
        poser(arm,'tete',(0,a,b),f=f);poser(arm,'queue',(0,0,2.5*b),f=f);poser(arm,'queue_bout',(0,2*a,0),f=f)
    cligner(L,30);cligner(L,80);A['Repos'].ranger(FIN['Repos'])
    debut('Saluer')
    poser(arm,'corps',f=6);poser(arm,'corps',(0,3,0),f=14);poser(arm,'corps',(0,3,0),f=60)
    poser(arm,'tete',f=6);poser(arm,'tete',(0,-6,0),f=16);poser(arm,'tete',(0,-6,0),f=58)
    poser(arm,'aileron_G',(0,-12,0),f=6)
    for i,f in enumerate(range(16,59,7)):
        poser(arm,'aileron_G',(0,64 if i%2 else 30,0),f=f);poser(arm,'main_G',(0,12 if i%2 else -12,0),f=f)
    poser(arm,'aileron_D',(0,8,0),f=16);poser(arm,'aileron_D',(0,8,0),f=58)
    cligner(L,36);A['Saluer'].ranger(FIN['Saluer'])
    debut('Marcher')
    for i,f in enumerate((1,7,13,19,25)):
        c=math.cos(i*math.pi/2);s=math.sin(i*math.pi/2)
        # le pied au sol recule, l'autre passe devant en se levant
        poser(arm,'pied_D',(-14*c,0,0),(0,-.13*c,.13*max(0,-s)+(.02 if c>0 else .16)*abs(c)),f=f)
        poser(arm,'pied_G',(14*c,0,0),(0,.13*c,.13*max(0,s)+(.02 if c<0 else .16)*abs(c)),f=f)
        poser(arm,'corps',(4,7*s,5*c),(.05*s,0,.035*abs(s)),f=f)
        poser(arm,'tete',(-3,-5*s,-4*c),f=f)
        poser(arm,'aileron_D',(0,-10+12*s,-18*c),f=f);poser(arm,'aileron_G',(0,10+12*s,-18*c),f=f)
        poser(arm,'queue',(0,0,14*s),f=f)
    for n,f in(('pied_D',10),('pied_G',22)):poser(arm,n,(10,0,0),(0,.092,.115),f=f)  # le talon se leve avant la pointe
    for n,f in(('pied_G',4),('pied_D',16)):poser(arm,n,(-2,0,0),(0,.09,.16),f=f)
    A['Marcher'].ranger(FIN['Marcher'])
    neutre();return A
if __name__=='__main__':
    woinux.construire();arm,L=rig.creer();A=animer(arm,L);studio.installer()
    sc=woinux.sc;sc.frame_start,sc.frame_end,sc.render.fps=1,FIN['Saluer'],24
    A['Saluer'].activer();sc.frame_set(1);sc.render.filepath='//woinux_anime_'
    bpy.context.preferences.filepaths.save_version=0
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(woinux.sortie(),'woinux2_anime.blend'))
