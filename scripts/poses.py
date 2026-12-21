"""Genere woinux2_poses.blend : image 1 en Gaulois, image 2 en Noel, image 3 assis devant son portable."""
import os,sys
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import bpy
import woinux,studio,rig,accessoires
from rig import poser
def pose(arm,L,nom,f=None):
    """Applique une pose, avec des cles si f est donne."""
    P={n:{} for n in rig.OS};lid=0
    if nom=='Gaulois':
        P.update(corps=dict(rot=(-3,3,6)),tete=dict(rot=(-4,-5,6)),aileron_G=dict(rot=(0,48,0)),main_G=dict(rot=(0,14,0)),
         aileron_D=dict(rot=(0,22,-20)),pied_D=dict(rot=(0,0,12)),pied_G=dict(rot=(0,0,-6),loc=(-.03,-.06,0)),queue_bout=dict(rot=(0,14,0)))
    if nom=='Noel':
        P.update(tete=dict(rot=(0,5,-4)),corps=dict(rot=(0,-3,0)),aileron_G=dict(rot=(0,38,0)),aileron_D=dict(rot=(0,-38,0)),
         pied_G=dict(rot=(0,0,-14)),pied_D=dict(rot=(0,0,14)));lid=.28
    if nom=='Assis':
        for s,k in(('G',-1),('D',1)):
            P['pied_'+s]=dict(rot=(-72,0,14*k),loc=(.27*k,-.62,.026))
            P['aileron_'+s]=dict(rot=(0,14*k,-52*k));P['main_'+s]=dict(rot=(0,0,-14*k))
        P.update(corps=dict(rot=(-3,0,0)),tete=dict(rot=(8,0,0)));lid=.3
    for n,a in P.items():poser(arm,n,f=f,**a)
    rig.fermer(L,lid,f)
CHOIX=('Gaulois','Noel','Assis')
def accessoire(nom,forme,arm):
    """Cree l'accessoire de la pose ; les coiffes suivent la tete."""
    if nom=='Assis':return accessoires.portable()
    O=(accessoires.casque if nom=='Gaulois' else accessoires.bonnet)(*forme)
    for o in O:rig.attacher(o,arm,lambda n,v:{'tete':1})
    return O
if __name__=='__main__':
    forme=woinux.construire();arm,L=rig.creer();sc=woinux.sc
    for o in[arm]+L:
        a=o.animation_data_create();a.action=bpy.data.actions.new('Poses_'+o.name)
    for f,n in enumerate(CHOIX,1):
        pose(arm,L,n,f)
        for o in accessoire(n,forme,arm):
            for g in range(1,len(CHOIX)+1):
                o.hide_render=o.hide_viewport=g!=f
                o.keyframe_insert('hide_render',frame=g);o.keyframe_insert('hide_viewport',frame=g)
        sc.timeline_markers.new(n,frame=f)
    studio.installer((-2.9,-6.9,1.9));sc.frame_start,sc.frame_end=1,len(CHOIX);sc.frame_set(1)
    sc.render.filepath='//woinux_pose_';bpy.context.preferences.filepaths.save_version=0
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(woinux.sortie(),'woinux2_poses.blend'))
