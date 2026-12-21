"""Genere woinux2.blend : modele en couleurs, camera et eclairage."""
import os,sys
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import bpy
import woinux,studio
woinux.construire();studio.installer()
woinux.sc.render.filepath='//woinux_render.png'
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(woinux.sortie(),'woinux2.blend'))
