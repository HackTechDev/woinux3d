"""Squelette de Woinux : os, poids, paupieres, et aides pour poser des cles.

Les cles s'expriment dans les axes du personnage (X a droite de l'image, -Y vers l'avant, Z en haut).
"""
import math
import bpy,bmesh
from mathutils import Euler,Matrix,Vector
import woinux
OS={ # nom : (tete, bout, parent)
 'racine':((0,0,0),(0,.3,0),None),
 'corps':((0,0,.12),(0,0,.85),'racine'),
 'tete':((0,0,.85),(0,0,1.9),'corps'),
 'pied_G':((-.372,0,.06),(-.372,-.6,.06),'racine'),'pied_D':((.372,0,.06),(.372,-.6,.06),'racine'),
 'aileron_G':((-.62,0,.9),(-.84,-.02,.89),'corps'),'aileron_D':((.62,0,.9),(.84,-.02,.89),'corps'),
 'main_G':((-.84,-.02,.89),(-1.05,-.05,.85),'aileron_G'),'main_D':((.84,-.02,.89),(1.05,-.05,.85),'aileron_D'),
 'queue':((0,.42,.28),(-.6,.55,.26),'corps'),'queue_bout':((-.6,.55,.26),(-.76,.5,.55),'queue')}
def rampe(a,b,x):
    t=max(0,min(1,(x-a)/(b-a)));return t*t*(3-2*t)
def poids(nom,v):
    """Repartition de chaque sommet entre les os."""
    c=nom[-1]
    if nom in('Corps','Ventre') or nom.startswith(('Bouche','Langue','Dent_','Levres')):t=rampe(.6,1.0,v.z);return {'tete':t,'corps':1-t}
    if nom.startswith('Sabot'):return {'pied_'+c:1}
    if nom.startswith('Aileron'):  # la base reste solidaire du corps, sinon elle en ressort quand l'aileron se leve
        t=rampe(.76,.92,abs(v.x));b=rampe(.63,.77,abs(v.x));q=rampe(.6,1.0,v.z)
        return {'main_'+c:t*b,'aileron_'+c:(1-t)*b,'tete':(1-b)*q,'corps':(1-b)*(1-q)}
    if nom.startswith('Queue'):  # la base reste plantee dans le dos
        t=rampe(.28,.42,v.z)*rampe(.5,.62,-v.x);b=rampe(.12,.26,math.hypot(v.x,v.y-.3))
        return {'queue_bout':t*b,'queue':(1-t)*b,'corps':1-b}
    return {'tete':1}
def attacher(o,arm,f=None):
    """Lie un objet au squelette ; f(nom,sommet) donne les poids."""
    g={}
    for v in o.data.vertices:
        for n,p in(f or poids)(o.name,v.co).items():
            if p>0:g.setdefault(n,o.vertex_groups.get(n) or o.vertex_groups.new(name=n)).add([v.index],p,'REPLACE')
    o.parent=arm;m=o.modifiers.new('Squelette','ARMATURE');m.object=arm
    m.use_deform_preserve_volume=o.name.startswith('Queue')  # la queue tourne jusqu'a 150 degres
def creer():
    """Cree le squelette et les paupieres pour le personnage construit. Renvoie (squelette, paupieres)."""
    col=woinux.col;ad=bpy.data.armatures.new('Squelette');arm=bpy.data.objects.new('Squelette',ad);col.objects.link(arm)
    bpy.context.view_layer.objects.active=arm;bpy.ops.object.mode_set(mode='EDIT')
    for n,(a,b,p) in OS.items():
        e=ad.edit_bones.new(n);e.head,e.tail=a,b
        if p:e.parent=ad.edit_bones[p]
    ad.edit_bones['racine'].use_deform=False
    bpy.ops.object.mode_set(mode='OBJECT');arm.show_in_front=True;ad.display_type='STICK'
    for p in arm.pose.bones:p.rotation_mode='QUATERNION'
    for o in list(col.objects):
        if o.type=='MESH':attacher(o,arm)
    bpy.data.objects.remove(woinux.root);woinux.root=arm
    L=[]
    for s in 'GD':
        V=[v.co for v in bpy.data.objects['Oeil_'+s].data.vertices]
        lo,hi=[Vector([f(v[i] for v in V) for i in range(3)]) for f in(min,max)];c=(lo+hi)/2;r=(hi-lo)/2+Vector((.6,.6,.6))*woinux.S
        # support deforme aux dimensions de l'oeil ; la paupiere, demi-sphere, tourne dedans autour de X
        e=bpy.data.objects.new('Orbite_'+s,None);col.objects.link(e);e.empty_display_size=.05
        e.parent=arm;e.parent_type='BONE';e.parent_bone='tete'
        bpy.context.view_layer.update();e.matrix_world=Matrix.Translation(c)@Matrix.Diagonal((*r,1))
        bm=bmesh.new();n,m=32,20
        G=[[bm.verts.new((-math.cos(math.pi*(i+.02)/(n+.04)),math.sin(math.pi*(i+.02)/(n+.04))*math.sin(math.pi*j/m),math.sin(math.pi*(i+.02)/(n+.04))*math.cos(math.pi*j/m))) for j in range(m+1)] for i in range(n+1)]
        for i in range(n):
            for j in range(m):bm.faces.new((G[i][j],G[i][j+1],G[i+1][j+1],G[i+1][j]))
        bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
        if sum((f.normal.dot(f.calc_center_median()) for f in bm.faces))<0:bmesh.ops.reverse_faces(bm,faces=bm.faces)
        me=bpy.data.meshes.new('Paupiere_'+s);bm.to_mesh(me);bm.free();me.shade_smooth();me.materials.append(woinux.M['body'])
        o=bpy.data.objects.new('Paupiere_'+s,me);col.objects.link(o);o.parent=e;L.append(o)
    return arm,L
def poser(arm,nom,rot=(0,0,0),loc=(0,0,0),ech=(1,1,1),f=None):
    """Place un os (degres, unites Blender) et enregistre une cle a l'image f."""
    if nom=='queue':  # vers l'avant (z>0) la queue toucherait le corps : on y reduit son balancement
        z=rot[2];rot=(rot[0],rot[1],.6*z-.4*(math.sqrt(z*z+16)-4))
    p=arm.pose.bones[nom];b=p.bone.matrix_local.to_quaternion();r=Euler([math.radians(a) for a in rot]).to_quaternion()
    p.rotation_quaternion=b.inverted()@r@b;p.location=b.inverted()@Vector(loc);p.scale=ech
    if f is not None:
        for c in('rotation_quaternion','location','scale'):p.keyframe_insert(c,frame=f)
def fermer(L,taux,f=None):
    """Ferme les paupieres : 0 ouvert, 1 ferme."""
    for o in L:
        o.rotation_euler.x=math.pi*taux
        if f is not None:o.keyframe_insert('rotation_euler',index=0,frame=f)
class Action:
    """Une animation nommee, partagee par le squelette et les paupieres."""
    def __init__(s,nom,objets):
        s.nom,s.objets=nom,objets;s.act=bpy.data.actions.new(nom);s.act.use_fake_user=True;s.slots={}
        for o in objets:
            a=o.animation_data_create();s.slots[o]=s.act.slots.new('OBJECT',o.name);a.action=s.act;a.action_slot=s.slots[o]
    def ranger(s,fin):
        """Range l'animation dans une piste NLA muette du meme nom."""
        for o in s.objets:
            a=o.animation_data;a.action=None;t=a.nla_tracks.new();t.name=s.nom
            b=t.strips.new(s.nom,1,s.act);b.action_slot=s.slots[o];b.action_frame_start=1;b.action_frame_end=fin;t.mute=True
    def activer(s):
        for o in s.objets:o.animation_data.action=s.act;o.animation_data.action_slot=s.slots[o]
