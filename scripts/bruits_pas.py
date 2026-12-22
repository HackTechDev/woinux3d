"""Synthetise les bruits de pas de Woinux pour le jeu Godot : godot/sons/pas_herbe_*.wav (sabot
dans l'herbe : choc sourd et froissement), godot/sons/pas_bois_*.wav (sabot sur des planches) et
godot/sons/pas_eau_*.wav (sabot qui patauge).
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
sortie=sys.argv[1] if len(sys.argv)>1 else os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','godot','sons')
os.makedirs(sortie,exist_ok=True)
for k in range(4):ecrire(herbe(k),os.path.join(sortie,'pas_herbe_%d.wav'%(k+1)))
for k in range(3):ecrire(bois(k),os.path.join(sortie,'pas_bois_%d.wav'%(k+1)))
for k in range(3):ecrire(eau(k),os.path.join(sortie,'pas_eau_%d.wav'%(k+1)))
print('bruits de pas dans',os.path.normpath(sortie))
