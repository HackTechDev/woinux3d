"""Rend des images du fichier Blender ouvert dans images/.

Arguments apres -- : cote en px, puis une liste image:nom (ex. 640 1:pose_gaulois 2:pose_noel).
"""
import os,sys
import bpy
a=sys.argv[sys.argv.index('--')+1:];sc=bpy.context.scene
sc.cycles.samples=24;sc.render.resolution_x=sc.render.resolution_y=int(a[0])
for x in a[1:]:
    f,n=x.split(':');sc.frame_set(int(f))
    sc.render.filepath=os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))),'images',n+'.png');bpy.ops.render.render(write_still=True)
