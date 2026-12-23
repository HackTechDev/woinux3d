"""Geometrie de Woinux, commune au modele en couleurs et a la version a imprimer.

Tout est decrit en px du SVG (x, y vers le bas) puis converti par obj() :
X = (x-CX)*S, Z = (GY-y)*S, le personnage regarde vers -Y.
"""
import math
import os
from collections import Counter
import bpy,bmesh
import numpy as np
from mathutils import Vector
from mathutils.geometry import delaunay_2d_cdt
from svg import contours
RACINE=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
S=.02; CX=56.3; GY=102.9
def lin(h):
    v=[int(h[i:i+2],16)/255 for i in(1,3,5)]
    return [x/12.92 if x<=.04045 else((x+.055)/1.055)**2.4 for x in v]+[1]
def mat(n,h,rough=.35,coat=.4):
    m=bpy.data.materials.new(n);m.use_nodes=True
    b=next(x for x in m.node_tree.nodes if x.type=='BSDF_PRINCIPLED')
    b.inputs['Base Color'].default_value=lin(h);b.inputs['Roughness'].default_value=rough
    b.inputs['Coat Weight'].default_value=coat;b.inputs['Coat Roughness'].default_value=.12
    m.diffuse_color=lin(h);return m
def preparer():
    """Vide la scene et cree collection, objet parent et materiaux."""
    global sc,col,root,M
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc=bpy.context.scene
    col=bpy.data.collections.new('Woinux');sc.collection.children.link(col)
    root=bpy.data.objects.new('Woinux',None);col.objects.link(root);root.empty_display_size=.3
    M=dict(body=mat('Pelage','#7a5333'),belly=mat('Ventre','#bfac98'),eye=mat('Oeil','#f0eef0',.15,1),
     pupil=mat('Pupille','#050505',.1,1),shine=mat('Reflet','#ffffff',.3,0),snout=mat('Groin','#9a7a35',.3,.7),
     rim=mat('Groin_bord','#634403'),tusk=mat('Defenses','#b9aca0',.25,.7),hoof=mat('Sabots','#5d351d',.3,.7),
     tail=mat('Queue','#673b15'),brow=mat('Arcades','#a58670'),
     mouth=mat('Bouche','#4a0f12',.5,.2),tongue=mat('Langue','#d4606a',.4,.5),tooth=mat('Dents','#f4f0e8',.25,.8),lip=mat('Levres','#8c5a48',.4,.3))
def obj(n,vs,fs,m,smooth=True):
    me=bpy.data.meshes.new(n);me.from_pydata([[c*S for c in v] for v in vs],[],fs)
    bm=bmesh.new();bm.from_mesh(me);bmesh.ops.recalc_face_normals(bm,faces=bm.faces);bm.to_mesh(me);bm.free()
    o=bpy.data.objects.new(n,me);col.objects.link(o);o.parent=root
    for x in(m if isinstance(m,list) else [m]):me.materials.append(M[x])
    me.shade_smooth()
    return o
def cle(o,vs,nom='Fermee'):
    """Ajoute a o une cle de forme : vs, en px, donne la nouvelle place de chaque sommet."""
    if o.data.shape_keys is None:o.shape_key_add(name='Base',from_mix=False)
    k=o.shape_key_add(name=nom,from_mix=False)
    for d,v in zip(k.data,vs):d.co=Vector(v)*S
    return k
def loft(n,rings,m):
    k=len(rings[0]);vs=[tuple(p) for r in rings for p in r];fs=[]
    for i in range(len(rings)-1):
        for j in range(k):
            a=i*k+j;b=i*k+(j+1)%k;fs.append((a,b,b+k,a+k))
    for i in(0,len(rings)-1):
        c=len(vs);vs.append(tuple(np.mean(rings[i],axis=0)))
        for j in range(k):fs.append((i*k+j,i*k+(j+1)%k,c))
    return obj(n,vs,fs,m)
def cr(xs,ys,x):  # interpolation cubique monotone
    xs=np.array(xs,float);ys=np.array(ys,float);h=np.diff(xs);d=np.diff(ys)/h
    m=np.r_[d[0],[0 if a*b<=0 else 2*a*b/(a+b) for a,b in zip(d,d[1:])],d[-1]]
    i=np.clip(np.searchsorted(xs,x)-1,0,len(h)-1);t=(x-xs[i])/h[i]
    return (2*t**3-3*t**2+1)*ys[i]+(t**3-2*t**2+t)*h[i]*m[i]+(-2*t**3+3*t**2)*ys[i+1]+(t**3-t**2)*h[i]*m[i+1]
TAU=2*math.pi
def construire(imp=False,renfort=1):
    """Cree toutes les pieces. imp=True : pieces fermees et pointes epaissies pour l'impression.

    renfort multiplie l'epaisseur des details fins (petites tailles). Renvoie la fonction
    demi-largeur du corps hw(Y) et le rapport profondeur/largeur."""
    preparer()
    # --- corps : profil releve sur la silhouette du SVG
    PY=[6.1,7.5,9,10.9,13.4,16.3,19.9,24,28.4,33.3,39.1,45.1,51,57,62,67,72,77,81.3,85.5,89.7,93,95.5,97.6,99.4,100.8,101.7,102.1]
    PW=[0,7.2,10.6,13.8,16.9,19.6,22.3,24.7,26.7,28.4,29.8,31,32.7,34.5,35.6,35.8,35.0,33.1,30.7,28,24.8,21.9,19,15.9,12.5,8.8,5,0]
    DEP=.86
    def hw(Y):  # demi-largeur ; w^2 est regulier aux poles
        return math.sqrt(max(0,float(cr(PY,np.array(PW)**2,min(max(Y,6.1),102.1)))))
    def front(X,Y):
        w=hw(Y);x=X-CX;return -DEP*math.sqrt(max(0,w*w-x*x))
    mid=(6.1+102.1)/2;H=48.0
    rings=[[(hw(Y)*math.cos(a),DEP*hw(Y)*math.sin(a),GY-Y) for a in np.linspace(0,TAU,96,endpoint=False)]
      for Y in [mid-H*math.cos(t) for t in np.linspace(.03,math.pi-.03,90)]]
    loft('Corps',rings,'body')
    # --- plaque epousant une surface
    global patch
    def patch(n,poly,f,m,off,thick,step,dome=0,trou=None,ferme=None):
        poly=[tuple(p) for p in poly];q=[poly[0]]
        for p in poly[1:]:
            if math.dist(p,q[-1])>step*.3:q.append(p)
        if math.dist(q[0],q[-1])<step*.3:q.pop()
        T=np.array(trou) if trou is not None else np.zeros((0,2))
        P=np.array(q);lo,hi=P.min(0),P.max(0);A,B=np.vstack([P,T]),np.vstack([np.roll(P,-1,0),np.roll(T,-1,0)])
        def dist(g):
            d=B-A;t=np.clip(((g-A)*d).sum(1)/(d*d).sum(1),0,1);return np.sqrt((((A+d*t[:,None])-g)**2).sum(1)).min()
        def dedans(g):  # dans le trou (pair-impair)
            c=False
            for a,b in zip(T,np.roll(T,-1,0)):
                if (a[1]>g[1])!=(b[1]>g[1]) and g[0]<a[0]+(g[1]-a[1])*(b[0]-a[0])/(b[1]-a[1]):c=not c
            return c
        pts=[Vector(p) for p in q]+[Vector(p) for p in T]
        for x in np.arange(lo[0],hi[0],step):
            for y in np.arange(lo[1],hi[1],step):
                if dist(np.array([x,y]))>step*.45 and not dedans((x,y)):pts.append(Vector((x,y)))
        faces=[list(range(len(q)))]+([list(range(len(q),len(q)+len(T)))] if len(T) else [])
        V,_,F,*_=delaunay_2d_cdt(pts,[],faces,1,1e-5)
        if len(T):F=[t for t in F if not dedans(np.mean([tuple(V[i]) for i in t],0))]
        Pe,Pf=P,np.roll(P,-1,0)
        def dist_ext(g):  # le bombe ne depend que du contour exterieur, pas du trou
            d=Pf-Pe;t=np.clip(((g-Pe)*d).sum(1)/(d*d).sum(1),0,1);return np.sqrt((((Pe+d*t[:,None])-g)**2).sum(1)).min()
        V=np.array([tuple(v) for v in V]);D=[dist_ext(v) for v in V]
        ht=[off+thick*math.sqrt(max(0,1-(1-min(1,d/(dome or 1e-6)))**2)) for d in D]
        vs=[(v[0]-CX,f(*v)-h,GY-v[1]) for v,h in zip(V,ht)];N=len(vs)
        if not imp:
            o=obj(n,vs,F,m)
            if ferme:  # cle de forme Fermee : ferme(x,y) deplace chaque point de la plaque
                cle(o,[(v[0]-CX,f(v[0],y2)-h,GY-y2) for v,h in zip(V,ht) for y2 in [ferme(v[0],v[1])]])
            return o
        # impression : on ferme la plaque en l'enfoncant dans le corps
        vs+=[(v[0]-CX,f(*v)+2.2,GY-v[1]) for v in V]
        E=Counter(tuple(sorted((t[i],t[(i+1)%len(t)]))) for t in F for i in range(len(t)))
        fs=[tuple(t) for t in F]+[tuple(i+N for i in reversed(t)) for t in F]+[(a,b,b+N,a+N) for (a,b),c in E.items() if c==1]
        return obj(n,vs,fs,m)
    shapes=contours(os.path.join(RACINE,'woinux2.svg'))
    def ell(cx,cy,rx,ry,n=64):return [(cx+rx*math.cos(a),cy+ry*math.sin(a)) for a in np.linspace(0,TAU,n,endpoint=False)]
    BROWS=[('Arcade_G','path4167'),('Arcade_D','path4155')]
    def brow(n,P):
        lo,hi=P[:,0].min(),P[:,0].max();xs=np.linspace(lo+.6,hi-.6,60);A,B=P,np.roll(P,-1,0);c=[]
        for x in xs:
            ys=[a[1]+(b[1]-a[1])*(x-a[0])/(b[0]-a[0]) for a,b in zip(A,B) if (a[0]-x)*(b[0]-x)<0]
            c.append((min(ys)+max(ys))/2)
        c=np.array(c)
        for _ in range(6):c[1:-1]=(c[:-2]+2*c[1:-1]+c[2:])/4
        t=np.linspace(0,1,60);rad=renfort*(.55+.55*np.sqrt(np.sin(np.pi*t).clip(0)))
        tube(n,[(x-CX,front(x,y)-.1,GY-y) for x,y in zip(xs,c)],rad,'brow')
    # --- yeux
    def ellipsoid(n,c,rad,m,rot=None,seg=48):
        R=[]
        for t in np.linspace(.04,math.pi-.04,seg//2):
            ring=[]
            for a in np.linspace(0,TAU,seg,endpoint=False):
                p=Vector((rad[0]*math.sin(t)*math.cos(a),-rad[1]*math.cos(t),rad[2]*math.sin(t)*math.sin(a)))
                if rot:p=rot@p
                ring.append((p.x+c[0],p.y+c[1],p.z+c[2]))
            R.append(ring)
        return loft(n,R,m)
    def eye(sfx,cx,cy,rx,ry,pup,hl):
        yc=front(cx,cy)+1.0;ryy=7.5
        ellipsoid('Oeil_'+sfx,(cx-CX,yc,GY-cy),(rx,ryy,ry),'eye')
        def f(X,Y):
            k=1-((X-cx)/rx)**2-((Y-cy)/ry)**2;return yc-ryy*math.sqrt(max(.0,k))
        px,py,a,b=pup
        patch('Pupille_'+sfx,ell(px,py,a,b),f,'pupil',*((.1,.6) if imp else (.02,.35)),.45,dome=1)
        patch('Reflet_'+sfx,ell(px+hl[0],py+hl[1],a*.3,b*.26,32),f,'shine',*((.75,.4) if imp else (.38,.12)),.2,dome=.4)
    eye('G',44.6,37.8,11.7,12.2,(51.4,37.5,3.7,4.35),(-.9,-2.0))
    eye('D',68.4,37.5,11.8,8.4,(60.3,37.5,2.5,2.55),(-.5,-1.1))
    # --- groin : cylindre aplati qui sort du visage
    SX,SY=56.3,47.8;FRONT=-39.
    R=[]
    for y,k in[(y+4,k) for y,k in[(-22,1.3),(-27,1.2),(-30,1.09),(-33,1.0),(-36,.97),(-37.6,1),(-38.5,.985),(-39,.94),(-39.2,.88),(-39.1,.8),(-39.,.6),(-39.,.3)]]:
        R.append([(SX-CX+11.3*k*math.cos(a),y,GY-SY+6.4*k*math.sin(a)) for a in np.linspace(0,TAU,72,endpoint=False)])
    loft('Groin',R,'snout')
    global tube
    def tube(n,pts,rad,m,closed=False,seg=20,flat=1,axe=None):
        P=np.array(pts,float);N=len(P);rs=[];prev=None
        for i in range(N):
            t=(P[(i+1)%N]-P[i-1]) if closed else P[min(i+1,N-1)]-P[max(i-1,0)]
            t/=np.linalg.norm(t)
            u=np.array(axe,float) if axe is not None else np.array([0,1.,0]) if prev is None else prev
            u=u-t*(u@t);u/=np.linalg.norm(u);prev=u;v=np.cross(t,u)
            rs.append([P[i]+rad[i]*(flat*u*math.cos(a)+v*math.sin(a)) for a in np.linspace(0,TAU,seg,endpoint=False)])
        if not closed:return loft(n,rs,m)
        vs=[tuple(p) for r in rs for p in r];fs=[(i*seg+j,i*seg+(j+1)%seg,((i+1)%N)*seg+(j+1)%seg,((i+1)%N)*seg+j) for i in range(N) for j in range(seg)]
        return obj(n,vs,fs,m)
    tube('Groin_bord',[(x-CX,-34.2,GY-y) for x,y in ell(SX,SY,11.2,6.3,96)],[.42]*96,'rim',True)
    for s,x in(('G',53.1),('D',59.5)):
        ellipsoid('Narine_'+s,(x-CX,-34.95,GY-47.8),(1.9,.35,2.3),'rim')
        tube('Narine_bord_'+s,[(a-CX,-35.05,GY-b) for a,b in ell(x,47.8,2,2.4,48)],[.3]*48,'snout',True,12)
    for n,i in BROWS:brow(n,shapes[i])
    # --- bouche ouverte sous le groin (dessin woinux_bouche) : creusee dans le corps
    MX,MT,MB,MW,MD=SX,55.0,64.2,7.4,5.5  # centre, haut, bas, demi-largeur, profondeur
    MC=(MT+.8+MB)/2
    global BOUCHE  # centre (a la surface du ventre) et demi-tailles de la bouche, pour les versions creuses
    BOUCHE=((MX-CX,front(MX,MC)-1.36,GY-MC),(MW,MD+1.2,(MB-MT)/2))
    def bord(t):  # contour : haut presque droit sous le groin, bas arrondi
        a=TAU*t
        if math.sin(a)<0:return (MX+MW*math.cos(a),MT+.8+.8*math.sin(a))
        return (MX+MW*math.cos(a)*(1-.25*math.sin(a)**2),MT+.8+(MB-MT-.8)*math.sin(a))
    NB=72;Bd=np.array([bord(t) for t in np.linspace(0,1,NB,endpoint=False)])
    for _ in range(14):Bd=(np.roll(Bd,1,0)+2*Bd+np.roll(Bd,-1,0))/4  # coins arrondis (pour le bourrelet des levres)
    Bd=[tuple(p) for p in Bd]
    BEL=1.36  # epaisseur du ventre a cet endroit
    def creux(k,d):  # anneau du creux : contour reduit de k, enfonce de d sous la surface du ventre
        R=[]
        for x,y in Bd:
            qx,qy=MX+(x-MX)*k,MC+(y-MC)*k;R.append((qx-CX,front(qx,qy)-BEL+d,GY-qy))
        return R
    niv=[(math.sqrt(max(0,1-(d/MD)**2)),d) for d in np.linspace(0,MD,14)[:-1]]
    # outil : le creux un peu plus profond, prolonge vers l'avant, ferme
    outil=loft('outil',[creux(1.04,-4)]+[creux(k*1.04 if i==0 else k,d+.15) for i,(k,d) in enumerate(niv)],'mouth')
    c_=o_=bpy.data.objects['Corps'];b=c_.modifiers.new('Bouche','BOOLEAN');b.object=outil;b.operation='DIFFERENCE';b.solver='MANIFOLD'
    bpy.context.view_layer.objects.active=c_;bpy.ops.object.modifier_apply(modifier='Bouche');bpy.data.objects.remove(outil)
    XB=(min(p[0] for p in Bd)+1e-3,max(p[0] for p in Bd)-1e-3)
    BA,BB=np.array(Bd),np.roll(np.array(Bd),-1,0)
    def levre(x,bas):  # bord de la bouche a l'abscisse x : croisement le plus bas (bas) ou le plus haut
        x=min(max(x,XB[0]),XB[1]);m=(BA[:,0]-x)*(BB[:,0]-x)<=0;A,B_=BA[m],BB[m]
        dx=np.where(B_[:,0]==A[:,0],1e-9,B_[:,0]-A[:,0]);ys=A[:,1]+(B_[:,1]-A[:,1])*(x-A[:,0])/dx
        return float(ys.max() if bas else ys.min())
    # bouche fermee (cle de forme Fermee, sauf a l'impression) : les deux bords se rejoignent sur une
    # ligne un peu souriante ; le ventre suit au-dessus (sur HF px) et au-dessous (sur BF px)
    HF,BF=3.0,7.0
    def ligne(x):h,b=levre(x,False),levre(x,True);return h+.2*(b-h)
    def ferme(x,y):
        if not XB[0]<x<XB[1]:return y
        h,b,c=levre(x,False),levre(x,True),ligne(x)
        if y<=h:return y if y<=h-HF else h-HF+(y-(h-HF))*(c-(h-HF))/HF
        if y>=b:return y if y>=b+BF else c+(y-b)*(b+BF-c)/BF
        return c
    def rentrer(o,prof):  # cle : chaque sommet sur la ligne de fermeture, au moins prof px derriere le ventre
        V=[]
        for v in o.data.vertices:
            x,y,Y=v.co.x/S+CX,v.co.y/S,GY-v.co.z/S;d=y-(front(x,Y)-BEL);Y2=ligne(min(max(x,XB[0]),XB[1]))
            V.append((x-CX,front(x,Y2)-BEL+max(d,prof),GY-Y2))
        cle(o,V)
    # paroi de la bouche : surface vue de l'avant (fermee en coque pour l'impression)
    R=[creux(k,d) for k,d in niv];k_=len(R[0])
    vs=[p for r in R for p in r];fs=[(i*k_+j,i*k_+(j+1)%k_,(i+1)*k_+(j+1)%k_,(i+1)*k_+j) for i in range(len(R)-1) for j in range(k_)]
    c=len(vs);vs.append(tuple(np.mean(R[-1],0)));fs+=[(len(R)*k_-k_+j,len(R)*k_-k_+(j+1)%k_,c) for j in range(k_)]
    if imp:
        Rb=[creux(k*1.1,d+1.2) for k,d in niv];n0=len(vs);vs+=[p for r in Rb for p in r]  # evase : pas de face confondue avec le bord du ventre
        fs+=[(n0+a,n0+d_,n0+c2,n0+b_) for a,b_,c2,d_ in fs[:(len(R)-1)*k_]]
        c2=len(vs);vs.append(tuple(np.array(vs[c])+(0,1.2,0)));fs+=[(n0+len(R)*k_-k_+(j+1)%k_,n0+len(R)*k_-k_+j,c2) for j in range(k_)]
        fs+=[(j,n0+j,n0+(j+1)%k_,(j+1)%k_) for j in range(k_)]
    o=obj('Bouche',vs,fs,'mouth')
    if not imp:  # faces tournees vers l'avant (elles ne se voient que de face)
        if sum(p.normal.y for p in o.data.polygons)>0:
            o.data.flip_normals()
        V=[]  # fermee : la paroi s'aplatit en une lame sous la ligne de fermeture
        for k,d in niv:
            for x,y in Bd:
                qx=MX+(x-MX)*k;Y2=ligne(qx);V.append((qx-CX,front(qx,Y2)-BEL+d,GY-Y2))
        V.append(tuple(np.mean(V[-k_:],0)));cle(o,V)
    o=ellipsoid('Langue',(MX+.3-CX,front(MX,MC)-BEL+MD*(.75 if imp else .62),GY-(MB-2.6)),(4.6,2.6,2.1),'tongue')
    if not imp:rentrer(o,1.0)
    L=np.array(creux(1.0,-.25))
    for _ in range(24):L=(np.roll(L,1,0)+2*L+np.roll(L,-1,0))/4  # coins plus doux pour le bourrelet epais
    o=tube('Levres',L,[min(.55*renfort,.8) if imp else .5]*NB,'lip',True,16,axe=(0,1,0))
    if not imp:  # fermee : les deux levres se rejoignent en un trait
        P=np.array([(p[0]+CX,GY-p[2]) for p in L]);r=.6;x0,x1=P[:,0].min()+r,P[:,0].max()-r
        xs=np.linspace(x1,x0,60);ls=[ligne(x) for x in xs]  # ovale allonge sur la ligne, bouts arrondis de rayon r
        St=[(x,l-r) for x,l in zip(xs,ls)]+[(x0-r*math.sin(a),ls[-1]-r*math.cos(a)) for a in np.linspace(0,math.pi,24)[1:-1]]
        St+=[(x,l+r) for x,l in zip(xs[::-1],ls[::-1])]+[(x1+r*math.sin(a),ls[0]+r*math.cos(a)) for a in np.linspace(0,math.pi,24)[1:-1]]
        St=np.array(St)
        def aire(Q):return np.sum(Q[:,0]*np.roll(Q[:,1],-1)-np.roll(Q[:,0],-1)*Q[:,1])
        if aire(St)*aire(P)<0:St=St[::-1]
        St=np.roll(St,-int(np.argmax(St[:,0])),0);i0=int(np.argmax(P[:,0]));Pr=np.roll(P,-i0,0)
        def abs_(Q):d=np.r_[0,np.cumsum(np.linalg.norm(np.diff(np.vstack([Q,Q[:1]]),axis=0),axis=1))];return d/d[-1]
        fP,fS=abs_(Pr)[:-1],abs_(St);Sx=np.r_[St[:,0],St[0,0]];Sy=np.r_[St[:,1],St[0,1]]
        Q=np.stack([np.interp(fP,fS,Sx),np.interp(fP,fS,Sy)],1);Q=np.roll(Q,i0,0)
        Lf=[(x-CX,front(x,Y)-BEL-.25,GY-Y) for x,Y in Q]
        t_=tube('tmp',Lf,[.5]*NB,'lip',True,16,axe=(0,1,0));cle(o,[tuple(v.co/S) for v in t_.data.vertices])
        me_=t_.data;bpy.data.objects.remove(t_);bpy.data.meshes.remove(me_)
    def croc(n,x,y,long,dz):  # cone qui part de la levre vers l'interieur de la bouche
        y0=front(x,y)-BEL+1.2;ts=np.linspace(-.2,1,14)  # part du bord, derriere la levre ; racine dans la paroi
        pts=[(x-CX,y0+.6*t,GY-(y+dz*t)) for t in ts]
        rad=[max(.95*(1-max(t,0))**.9,.45*min(renfort,1.3) if imp else .06) for t in ts]
        o=tube(n,pts,rad,'tooth',seg=16)
        if not imp:rentrer(o,1.5)
    for s_,sg in(('G',-1),('D',1)):
        x=MX+sg*3.6;croc('Dent_haut_'+s_,x,levre(x,False)+.3,3,3.0)
        x=MX+sg*4.2;croc('Dent_bas_'+s_,x,levre(x,True)-.6,3,-2.6)
    patch('Ventre',ell(55.9,72.95,24,27.4,120),front,'belly',.06,1.3,1.0,dome=5,trou=Bd,ferme=ferme)
    # --- courbes effilees
    def smooth(ctrl,n):
        c=np.array(ctrl,float);u=np.linspace(0,1,len(c));return np.stack([cr(u,c[:,k],np.linspace(0,1,n)) for k in range(c.shape[1])],1)
    for s,sg in(('G',-1),('D',1)):
        c=smooth([(8,-27,52.6,2.3),(11.5,-29.5,52.6,2.3),(14.1,-31.5,54.6,1.9),(14.2,-32.5,57.6,1.25),(12.6,-33,60.4,.65*renfort) if imp else (12.6,-33,60.8,.12)],32)
        tube('Defense_'+s,[(sg*a,b,z) for a,b,z,_ in c],c[:,3],'tusk')
    # --- ailerons : contour haut/bas du SVG, section lenticulaire
    xs=[26,29,31.5,34,37.5,41,45,48.5,51,52.6,53.2]
    top=[50.5,50.8,51.2,51.5,52,52.7,54.3,56.4,58.2,59.5,60.3]
    bot=[70,68.5,66,63,60.9,59.9,59.7,60,60.7,61.1,60.7]
    th=[max(h,.9*renfort) for h in(6,5.6,5,4.4,3.7,3.2,2.7,2.2,1.8,1.4,.9)] if imp else [6,5.6,5,4.4,3.6,3,2.4,1.8,1.2,.7,.2]
    for s,sg in(('G',-1),('D',1)):
        R=[]
        for x in np.linspace(26,53.2,48):
            a,b,h=[float(cr(xs,k,x)) for k in(top,bot,th)]
            R.append([(sg*x,-2.5*((x-26)/27)**2+h*math.cos(t),GY-(a+b)/2+(b-a)/2*math.sin(t)) for t in np.linspace(0,TAU,32,endpoint=False)])
        loft('Aileron_'+s,R,'body')
    # --- sabots fendus
    for s,sg in(('G',-1),('D',1)):
        c=(sg*18.6,-15);R=[]
        for z,k in[(0,.955),(.5,.985),(1.5,.998),(3.5,1)]+[(3.5+9.8*math.sin(t),math.cos(t)) for t in np.linspace(.08,1.52,22)]:
            R.append([(c[0]+15.4*k*math.cos(a),c[1]+19*k*math.sin(a),z) for a in np.linspace(0,TAU,72,endpoint=False)])
        o=loft('Sabot_'+s,R,'hoof')
        x=c[0];y0,y1=-40,-17
        cut=obj('cut',[(x-2.2,y0,-2),(x+2.2,y0,-2),(x,y0,8.5),(x-.3,y1,-2),(x+.3,y1,-2),(x,y1,3)],[(0,1,2),(3,5,4),(0,3,4,1),(1,4,5,2),(2,5,3,0)],'hoof')
        d=o.modifiers.new('Fente','BOOLEAN');d.object=cut;d.operation='DIFFERENCE';d.solver='EXACT'
        bpy.context.view_layer.objects.active=o;o.select_set(True)
        bpy.ops.object.modifier_apply(modifier='Fente');o.select_set(False)
        bpy.data.objects.remove(cut)
        o.data.shade_smooth();o.data.set_sharp_from_angle(angle=math.radians(40))
    # --- queue : deux meches
    def W(X,Y,y,r):return(X-CX,y,GY-Y,r)
    # elles partent du milieu du dos, passent derriere le corps et ressortent a gauche
    p1=W(19.5,74.5,25,.7*renfort) if imp else W(19.5,74,25,.1)
    p2=W(13.5,81,26,.7*renfort) if imp else W(13.5,80.5,26,.1)
    for n,c in(('Queue_1',[W(CX,88,14,2.8),W(54,88.3,25,3),W(44,89.3,30.5,3),W(31,90,30,2.9),W(21.5,87.5,27,2.9),W(18,81.5,25.5,2.1),p1]),
               ('Queue_2',[W(CX,90,14,2.2),W(53,90.3,24,2.4),W(43,91.2,29.5,2.5),W(29,91.5,29,2.5),W(18.5,90.5,27.5,2.5),W(13.5,86.5,26.5,1.8),p2])):
        c=smooth(c,60);tube(n,c[:,:3],c[:,3],'tail')
    return hw,DEP


def sortie():
    """Dossier de sortie : premier argument apres --, sinon la racine du projet."""
    import sys
    a=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
    return os.path.abspath(a[0]) if a else RACINE
