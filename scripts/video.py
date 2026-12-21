"""Rend les images manquantes du fichier ouvert dans le dossier donne apres --.

Une image deja rendue est sautee : on peut interrompre, reprendre, ou lancer deux rendus en meme temps.
"""
import os,sys
import bpy
sc=bpy.context.scene;r=sc.render;r.use_overwrite=False;r.use_placeholder=True;r.use_persistent_data=True
r.filepath=os.path.join(os.path.abspath(sys.argv[-1]),'####.png');bpy.ops.render.render(animation=True)
