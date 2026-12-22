"""Exporte godot/woinux.glb (le personnage articule et toutes ses animations) et copie la bande-son pour le projet Godot.

Animations a 24 images/s : Repos, Saluer, Marcher (anime.py), Spectacle (spectacle.py)
et celles du jeu, sur place (la physique de Godot deplace Woinux) : Sauter.
"""
import math,os,shutil,sys
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import bpy
import woinux,rig,anime,spectacle
from spectacle import Pose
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
if __name__=='__main__':
    woinux.construire();arm,L=rig.creer();anime.animer(arm,L)
    spectacle.animer(arm,L).ranger(spectacle.FIN)
    animation(arm,L,'Sauter',SAUT[-1][0]+1,sauter)
    for o in[arm]+L:o.animation_data.action=None
    for n in rig.OS:rig.poser(arm,n)
    rig.fermer(L,0);woinux.sc.render.fps=24
    d=os.path.join(woinux.sortie(),'godot');os.makedirs(d,exist_ok=True)
    shutil.copy(os.path.join(woinux.RACINE,'sons','woinux_spectacle.ogg'),d)
    bpy.ops.export_scene.gltf(filepath=os.path.join(d,'woinux.glb'),export_format='GLB',export_animation_mode='NLA_TRACKS',
        export_anim_slide_to_zero=True,export_force_sampling=True,export_frame_step=1,export_optimize_animation_size=True,
        export_def_bones=True,export_apply=True,export_yup=True,export_cameras=False,export_lights=False)
