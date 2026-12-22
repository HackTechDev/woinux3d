"""Genere woinux2_multicolore.3mf : une piece fermee par couleur, toutes emboitees sans se chevaucher."""
import os,sys,zipfile
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import bpy,bmesh
from mathutils import Vector
import woinux,solide
# de l'interieur vers l'exterieur : chaque couche est creusee par toutes les suivantes
COUCHES=[('Pelage','#7A5333',('Corps','Aileron_')),('Beige','#CDBBA7',('Ventre','Arcade_','Defense_')),
 ('Yeux','#FFFFFF',('Oeil_',)),('Pupilles','#101010',('Pupille_',)),('Reflets','#FFFFFF',('Reflet_',)),
 ('Bouche','#4A0F12',('Bouche',)),('Langue','#D4606A',('Langue',)),('Dents','#FFFFFF',('Dent_',)),('Levres','#8C5A48',('Levres',)),
 ('Groin','#B08A3C',('Groin','Narine_bord_')),('Brun fonce','#5D351D',('Groin_bord','Narine_','Sabot_','Queue_'))]
f=os.path.join(woinux.sortie(),'woinux2_multicolore.3mf')
woinux.construire(imp=True);k=solide.echelle();P={o.name:o for o in solide.pieces()}
def couche(n):  # le prefixe le plus long l'emporte (Groin_bord avant Groin)
    return max((len(p),i) for i,(_,_,ps) in enumerate(COUCHES) for p in ps if n.startswith(p))[1]
def copie(o):
    c=o.copy();c.data=o.data.copy();woinux.col.objects.link(c);return c
G=[]
for i in range(len(COUCHES)):
    L=[o for n,o in P.items() if couche(n)==i]
    for o in L[1:]:solide.booleen(L[0],o,'UNION')
    G.append(solide.couper_dessous(L[0]))
total=None;vol=0
for i in reversed(range(len(G))):
    c=copie(G[i])
    if total:
        solide.booleen(G[i],total,'DIFFERENCE',garder=True);solide.booleen(total,c,'UNION')
    else:total=c
def nettoyer(o):  # sommets confondus et faces degenerees laisses par les decoupes
    bm=bmesh.new();bm.from_mesh(o.data);bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=1e-6)
    bmesh.ops.dissolve_degenerate(bm,edges=bm.edges,dist=1e-6)
    bmesh.ops.delete(bm,geom=[e for e in bm.edges if not e.link_faces],context='EDGES')
    bmesh.ops.delete(bm,geom=[v for v in bm.verts if not v.link_edges],context='VERTS');bm.to_mesh(o.data);bm.free()
for o in G:nettoyer(o)
nettoyer(total)
def reparer(o):  # apres en_mm : une arete a 4 faces est separee en deux, une arete seule supprimee
    bm=bmesh.new();bm.from_mesh(o.data)
    bmesh.ops.delete(bm,geom=[e for e in bm.edges if not e.link_faces],context='EDGES')
    bmesh.ops.split_edges(bm,edges=[e for e in bm.edges if len(e.link_faces)>2])
    bm.to_mesh(o.data);bm.free()
def volume(o):
    bm=bmesh.new();bm.from_mesh(o.data);v=bm.calc_volume(signed=True);nm=sum(not e.is_manifold for e in bm.edges);bm.free();return v,nm
X=[];ids=[]
for i,((n,h,_),o) in enumerate(zip(COUCHES,G)):
    solide.en_mm(o,n,k);reparer(o);v,nm=volume(o);vol+=v
    print(f'COULEUR {n} {h} : {v/1000:.2f} cm3, aretes non-manifold {nm}')
    if nm or v<=0:sys.exit(f'ERREUR : {n} n\'est pas ferme')
    vs=''.join('<vertex x="%.5f" y="%.5f" z="%.5f"/>'%tuple(a.co) for a in o.data.vertices)
    ts=''.join('<triangle v1="%d" v2="%d" v3="%d"/>'%tuple(p.vertices) for p in o.data.polygons)
    X.append(f'<object id="{i+2}" name="{n}" type="model" pid="1" pindex="{i}"><mesh><vertices>{vs}</vertices><triangles>{ts}</triangles></mesh></object>')
    ids.append(f'<component objectid="{i+2}"/>')
solide.en_mm(total,'total',k);t=volume(total)[0]
print(f'SOMME {vol/1000:.2f} cm3, piece fusionnee {t/1000:.2f} cm3')
if abs(vol-t)>t*1e-3:sys.exit('ERREUR : les couleurs se chevauchent ou laissent un vide')
mats=''.join(f'<base name="{n}" displaycolor="{h}"/>' for n,h,_ in COUCHES)
N=len(G)+2
modele=('<?xml version="1.0" encoding="UTF-8"?>\n<model unit="millimeter" xml:lang="fr" xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02">'
 f'<metadata name="Title">Woinux</metadata><metadata name="LicenseTerms">CC BY-SA 4.0</metadata><resources><basematerials id="1">{mats}</basematerials>'
 +''.join(X)+f'<object id="{N}" name="Woinux" type="model"><components>{"".join(ids)}</components></object></resources><build><item objectid="{N}"/></build></model>')
with zipfile.ZipFile(f,'w',zipfile.ZIP_DEFLATED) as z:
    def ajouter(nom,txt):z.writestr(zipfile.ZipInfo(nom,(2026,1,1,0,0,0)),txt,zipfile.ZIP_DEFLATED)
    ajouter('[Content_Types].xml','<?xml version="1.0" encoding="UTF-8"?>\n<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="model" ContentType="application/vnd.ms-package.3dmanufacturing-3dmodel+xml"/></Types>')
    ajouter('_rels/.rels','<?xml version="1.0" encoding="UTF-8"?>\n<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Target="/3D/3dmodel.model" Id="rel0" Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel"/></Relationships>')
    ajouter('3D/3dmodel.model',modele)
print('OK',f)
