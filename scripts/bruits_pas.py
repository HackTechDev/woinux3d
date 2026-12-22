"""Synthetise les bruits de pas de Woinux pour le jeu Godot : godot/sons/pas_herbe_*.wav (sabot
dans l'herbe : choc sourd et froissement), godot/sons/pas_bois_*.wav (sabot sur des planches) et
godot/sons/pas_eau_*.wav (sabot qui patauge), et selon le sol : pas_terre_* (terre battue du
sentier), pas_feuilles_* (feuilles mortes), pas_neige_* (neige qui crisse), pas_flaque_* (petite
flaque) et pas_cailloux_* (cailloux et pierres).
Mono, 44,1 kHz. Plusieurs variantes, que le jeu tire au hasard.

    python3 scripts/bruits_pas.py [dossier de sortie]
"""
import math,os,sys,wave
import numpy as np
T=44100;rng=np.random.default_rng(7)
def temps(d):return np.arange(int(d*T))/T
def bande(x,a,b):
    F=np.fft.rfft(x);f=np.fft.rfftfreq(len(x),1/T)+1e-6
    return np.fft.irfft(F/np.sqrt(1+(a/f)**4)/np.sqrt(1+(f/b)**4),len(x))
def bruit(d,a,b):
    x=bande(rng.normal(0,1,int(d*T)),a,b);return x/np.abs(x).max()
def attaque(x,a=.003):
    n=int(a*T);x=x.copy();x[:n]*=np.linspace(0,1,n);return x
def ecrire(x,chemin):
    x=attaque(x);x=x/np.abs(x).max()*.7;n=int(.01*T);x[-n:]*=np.linspace(1,0,n)
    with wave.open(chemin,'wb') as w:
        w.setnchannels(1);w.setsampwidth(2);w.setframerate(T);w.writeframes((x*32767).astype('<i2').tobytes())
def herbe(k):
    d=.32;t=temps(d);g=rng.uniform(.85,1.15)
    choc=np.sin(2*math.pi*np.cumsum(70*g+90*np.exp(-t*45))/T)*np.exp(-t*32)
    froisse=bruit(d,1400*g,7000)*np.exp(-t*rng.uniform(16,24))*(1+.6*np.sin(2*math.pi*rng.uniform(25,45)*t))
    craque=np.zeros(len(t))
    for _ in range(rng.integers(3,7)):  # brins qui cassent
        i=int(rng.uniform(.005,.08)*T);c=bruit(.012,2500,9000)*np.exp(-temps(.012)*400);craque[i:i+len(c)]+=c*rng.uniform(.2,.5)
    return .9*choc+.45*froisse+craque
def bois(k):
    d=.38;t=temps(d);g=rng.uniform(.9,1.1)
    x=sum(a*np.sin(2*math.pi*f*g*t+rng.uniform(0,6))*np.exp(-t*r) for f,a,r in [(180,1,22),(410,.6,30),(760,.35,45),(1270,.2,60)])
    return x+.5*bruit(d,800,5000)*np.exp(-t*160)+.6*np.sin(2*math.pi*np.cumsum(90+60*np.exp(-t*50))/T)*np.exp(-t*30)
def eau(k):
    d=.5;t=temps(d);g=rng.uniform(.9,1.1)
    x=bruit(d,300*g,5000)*np.exp(-t*9)*(.4+.6*np.exp(-t*30))
    for _ in range(rng.integers(5,10)):  # gouttes et bulles
        i=int(rng.uniform(.02,.3)*T);n=int(.05*T);tt=temps(.05);f=rng.uniform(600,1600)*g
        x[i:i+n]+=rng.uniform(.2,.5)*np.sin(2*math.pi*np.cumsum(f*(1+2*tt/.05))/T)*np.exp(-tt*70)
    return x+.7*np.sin(2*math.pi*np.cumsum(80+60*np.exp(-t*40))/T)*np.exp(-t*35)
def terre(k):
    d=.3;t=temps(d);g=rng.uniform(.85,1.15)
    choc=np.sin(2*math.pi*np.cumsum(60*g+70*np.exp(-t*50))/T)*np.exp(-t*38)
    frotte=bruit(d,300*g,2500)*np.exp(-t*rng.uniform(25,35))
    return choc+.5*frotte
def feuilles(k):
    d=.42;t=temps(d);g=rng.uniform(.9,1.1)
    x=.5*np.sin(2*math.pi*np.cumsum(70*g+60*np.exp(-t*45))/T)*np.exp(-t*35)
    x+=.25*bruit(d,1500,9000)*np.exp(-t*10)
    for _ in range(rng.integers(14,24)):  # feuilles seches qui craquent
        i=int(rng.uniform(.0,.25)*T);c=bruit(.02,2000,12000)*np.exp(-temps(.02)*250);x[i:i+len(c)]+=c*rng.uniform(.2,.7)
    return x
def neige(k):
    d=.4;t=temps(d);g=rng.uniform(.9,1.1)
    env=np.exp(-((t-.09)/.07)**2)
    x=bruit(d,900*g,6000)*env
    for _ in range(rng.integers(25,40)):  # grains qui crissent
        i=int(rng.uniform(.02,.2)*T);c=bruit(.006,3000,9000)*np.exp(-temps(.006)*600);x[i:i+len(c)]+=c*rng.uniform(.2,.5)
    return x+.4*np.sin(2*math.pi*np.cumsum(65*g+40*np.exp(-t*40))/T)*np.exp(-t*30)
def flaque(k):
    d=.35;t=temps(d);g=rng.uniform(.9,1.1)
    x=.6*bruit(d,500*g,6000)*np.exp(-t*16)
    for _ in range(rng.integers(3,6)):
        i=int(rng.uniform(.01,.15)*T);n=int(.04*T);tt=temps(.04);f=rng.uniform(900,2000)*g
        x[i:i+n]+=rng.uniform(.15,.35)*np.sin(2*math.pi*np.cumsum(f*(1+2*tt/.04))/T)*np.exp(-tt*90)
    y=terre(k);n=min(len(x),len(y));x=x[:n]+.6*y[:n]
    return x
def cailloux(k):
    d=.35;t=temps(d);g=rng.uniform(.9,1.1)
    x=.7*np.sin(2*math.pi*np.cumsum(75*g+80*np.exp(-t*60))/T)*np.exp(-t*40)
    for _ in range(rng.integers(6,12)):  # cailloux qui roulent et s'entrechoquent
        i=int(rng.uniform(.0,.18)*T);tt=temps(.03);f=rng.uniform(1800,4200)
        c=np.sin(2*math.pi*f*tt)*np.exp(-tt*rng.uniform(120,220));x[i:i+len(c)]+=c*rng.uniform(.15,.4)
    return x+.3*bruit(d,1000,7000)*np.exp(-t*30)
sortie=sys.argv[1] if len(sys.argv)>1 else os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','godot','sons')
os.makedirs(sortie,exist_ok=True)
for k in range(4):ecrire(herbe(k),os.path.join(sortie,'pas_herbe_%d.wav'%(k+1)))
for k in range(3):ecrire(bois(k),os.path.join(sortie,'pas_bois_%d.wav'%(k+1)))
for k in range(3):ecrire(eau(k),os.path.join(sortie,'pas_eau_%d.wav'%(k+1)))
for nom,f in [('terre',terre),('feuilles',feuilles),('neige',neige),('flaque',flaque),('cailloux',cailloux)]:
    for k in range(3):ecrire(f(k),os.path.join(sortie,'pas_%s_%d.wav'%(nom,k+1)))
print('bruits de pas dans',os.path.normpath(sortie))
