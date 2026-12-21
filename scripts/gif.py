"""Rend une rotation complete de Woinux en images PNG, a partir de woinux2.blend.

Argument apres -- : dossier de sortie. Voir le README pour l'assemblage en GIF.
"""
import math,os,sys
import bpy
N=30;D=sys.argv[-1];sc=bpy.context.scene
sc.cycles.samples=12;sc.render.use_persistent_data=True;sc.render.resolution_x=sc.render.resolution_y=320
o=bpy.data.objects['Woinux']
for i in range(N):
    o.rotation_euler.z=2*math.pi*i/N
    sc.render.filepath=os.path.join(D,f'{i:03d}.png');bpy.ops.render.render(write_still=True)
