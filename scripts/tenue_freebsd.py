"""Genere woinux2_freebsd.blend : tenue FreeBSD (t-shirt a l'orbe cornu, cornes rouges, bulle) et boucle animee de 4 s.

L'embleme est redessine ici (disque et deux cornes) d'apres le logo de FreeBSD,
marque de la FreeBSD Foundation ; aucun fichier du logo n'est copie dans le projet.
"""
import math,os,sys
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import numpy as np
import woinux,tenue
from woinux import CX,GY,S,TAU
def bezier(a,c,b,n=14):return [tuple((1-t)**2*np.array(a)+2*t*(1-t)*np.array(c)+t*t*np.array(b)) for t in np.linspace(0,1,n)][1:]
def orbe():
    """Disque et cornes, rayon 1, y vers le haut."""
    def arc(a,b):return [(math.cos(t),math.sin(t)) for t in np.radians(np.linspace(a,b,max(3,int(abs(b-a)/4))))]
    def u(a):return (math.cos(math.radians(a)),math.sin(math.radians(a)))
    P=bezier(u(12),(1.3,.75),(1.12,1.32))      # corne droite : bord exterieur, pointe, bord interieur
    P+=bezier((1.12,1.32),(.85,.95),u(62))
    P+=arc(62,118)
    P+=bezier(u(118),(-.85,.95),(-1.12,1.32))
    P+=bezier((-1.12,1.32),(-1.3,.75),u(168))
    P+=arc(168,372)[1:-1]
    return np.array(P)*[1,-1]   # y vers le bas, comme le SVG
def logo(n,cx,cy,h,miroir,f):
    O=orbe();H=O[:,1].max()-O[:,1].min();P=tenue.caler(O,cx,cy,h);k=h/H   # k : px par rayon
    c0=(P.min(0)+P.max(0))/2+[0,k*(H/2-1)]   # centre du disque : la boite englobante inclut les cornes
    dos=n=='Logo_dos';ep=.55
    woinux.patch(n,P,f,'logo',-.6 if dos else .05,0 if dos else ep,.8,dome=.6)
    # le globe en tissu rouge, decale vers la droite et le bas : il laisse un croissant blanc en reflet
    c=c0+[(-1 if miroir else 1)*.14*k,.12*k];d=[(c[0]+.76*k*math.cos(t),c[1]+.8*k*math.sin(t)) for t in np.linspace(0,TAU,72,endpoint=False)]
    woinux.patch(n+'_globe',d,f,'tissu',-.7 if dos else .05+ep+.05,0 if dos else .12,.6,dome=.4)
def cornes(hw,dep):
    Y0=next(Y for Y in np.arange(5,40,.1) if hw(Y)>=13)
    for s in(-1,1):
        T=np.linspace(0,1,20);P=[(s*(10.5+9*t+2*t*t-3*t**3),-2.5*t,GY-(Y0+1.5)+16*t-1*t*t) for t in T]
        woinux.tube('Corne_'+'GD'[s>0],P,[4.6*(1-t)**.75+.25 for t in T],'corne')
def coiffe(hw,dep):
    woinux.M['corne']=woinux.mat('Corne','#d0141c',.22,1);cornes(hw,dep)
if __name__=='__main__':
    tenue.generer('FreeBSD','woinux_freebsd','#ab2b28','#7d1d1b',logo,coiffe,('The Power','to Serve'),'#5a1010')
