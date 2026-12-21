"""Exporte godot/woinux.glb (le personnage articule et toutes ses animations) et copie la bande-son pour le projet Godot.

Animations : Repos, Saluer, Marcher (anime.py) et Spectacle (spectacle.py), a 24 images/s.
"""
import os,shutil,sys
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import bpy
import woinux,rig,anime,spectacle
if __name__=='__main__':
    woinux.construire();arm,L=rig.creer();anime.animer(arm,L)
    spectacle.animer(arm,L).ranger(spectacle.FIN)
    for o in[arm]+L:o.animation_data.action=None
    for n in rig.OS:rig.poser(arm,n)
    rig.fermer(L,0);woinux.sc.render.fps=24
    d=os.path.join(woinux.sortie(),'godot');os.makedirs(d,exist_ok=True)
    shutil.copy(os.path.join(woinux.RACINE,'sons','woinux_spectacle.ogg'),d)
    bpy.ops.export_scene.gltf(filepath=os.path.join(d,'woinux.glb'),export_format='GLB',export_animation_mode='NLA_TRACKS',
        export_anim_slide_to_zero=True,export_force_sampling=True,export_frame_step=1,export_optimize_animation_size=True,
        export_def_bones=True,export_apply=True,export_yup=True,export_cameras=False,export_lights=False)
