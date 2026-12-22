"""Synthetise la voix de Woinux pour le jeu Godot : petits grognements de sanglier selon l'humeur,
dans godot/sons/voix_<humeur>_<n>.wav : content (deux grognements qui montent), petit (un seul,
bref), surpris (un cri qui monte vite), decu (un grognement qui descend), ronflement, salut (petit
cri joyeux qui monte et redescend) et fouille (reniflements et grognements du groin dans la terre).
Mono, 44,1 kHz. Plusieurs variantes, que le jeu tire au hasard.

    python3 scripts/voix.py [dossier de sortie]
"""
import math,os,sys,wave
import numpy as np
T=44100;rng=np.random.default_rng(11)
def temps(d):return np.arange(int(d*T))/T
def bande(x,a,b):
    F=np.fft.rfft(x);f=np.fft.rfftfreq(len(x),1/T)+1e-6
    return np.fft.irfft(F/np.sqrt(1+(a/f)**4)/np.sqrt(1+(f/b)**4),len(x))
def formants(x,fs):
    """Filtre la source par des bosses de resonance (voyelle sourde, groin)."""
    F=np.fft.rfft(x);f=np.fft.rfftfreq(len(x),1/T)
    g=sum(a*np.exp(-((f-c)/l)**2) for c,l,a in fs)+.05
    return np.fft.irfft(F*g,len(x))
def grogne(d,f0,f1,rugueux=.5,voyelle=((400,180,1),(900,250,.6),(2300,400,.2))):
    t=temps(d);f=f0+(f1-f0)*(t/d)
    f=f*(1+.03*np.sin(2*math.pi*7*t))
    ph=2*math.pi*np.cumsum(f)/T
    x=2*((ph/(2*math.pi))%1)-1  # dent de scie : voix rauque
    x=x*(1+rugueux*rng.normal(0,1,len(t))*.5)  # rugosite du groin
    x=formants(x,voyelle)
    env=np.minimum(1,t/.02)*np.minimum(1,(d-t)/.06)
    return x*env
def silence(d):return np.zeros(int(d*T))
def ecrire(x,chemin):
    x=x/np.abs(x).max()*.7
    n=int(.01*T);x[-n:]*=np.linspace(1,0,n)
    with wave.open(chemin,'wb') as w:
        w.setnchannels(1);w.setsampwidth(2);w.setframerate(T);w.writeframes((x*32767).astype('<i2').tobytes())
def content(k):
    g=rng.uniform(.9,1.15)
    return np.concatenate([grogne(.16,110*g,135*g),silence(.06),grogne(.2,120*g,170*g)])
def petit(k):
    g=rng.uniform(.85,1.2);return grogne(rng.uniform(.14,.22),120*g,105*g,.6)
def surpris(k):
    g=rng.uniform(.9,1.1)
    return grogne(.3,160*g,420*g,.35,((600,200,1),(1300,300,.7),(2800,500,.3)))
def decu(k):
    g=rng.uniform(.9,1.1)
    return grogne(.55,150*g,80*g,.7,((350,150,1),(800,220,.5),(2200,400,.15)))
def ronflement(k):
    d=1.3;t=temps(d);g=rng.uniform(.9,1.1)
    # inspiration : vibration lente du voile, bruit grave
    flutter=(1+np.sin(2*math.pi*28*g*t))/2
    bruit=bande(rng.normal(0,1,len(t)),80,900)
    insp=bruit*flutter*np.exp(-((t-.45)/.3)**2)
    # expiration : souffle doux, un peu siffle
    exp=bande(rng.normal(0,1,len(t)),600,3000)*.25*np.exp(-((t-1.0)/.18)**2)
    return insp+exp
sortie=sys.argv[1] if len(sys.argv)>1 else os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','godot','sons')
os.makedirs(sortie,exist_ok=True)
for nom,f,n in [('content',content,3),('petit',petit,3),('surpris',surpris,3),('decu',decu,2),('ronflement',ronflement,2)]:
    for k in range(n):ecrire(f(k),os.path.join(sortie,'voix_%s_%d.wav'%(nom,k+1)))
# ajoutees ensuite (apres les autres, pour ne pas changer leurs tirages au hasard)
def salut(k):
    g=rng.uniform(.95,1.1)
    return np.concatenate([grogne(.12,220*g,380*g,.25,((700,220,1),(1500,300,.8),(3000,500,.3))),
        grogne(.16,380*g,300*g,.25,((700,220,1),(1500,300,.8),(3000,500,.3)))])
def renifle(d):
    t=temps(d);return bande(rng.normal(0,1,len(t)),900,5000)*np.sin(math.pi*t/d)**2*.6
def fouille(k):
    g=rng.uniform(.9,1.1);m=[]
    for _ in range(3):m+=[renifle(rng.uniform(.07,.11)),silence(rng.uniform(.04,.08))]
    m+=[grogne(.18,100*g,90*g,.8),silence(.08),renifle(.09),silence(.05),grogne(.14,95*g,110*g,.8)]
    return np.concatenate(m)
for nom,f,n in [('salut',salut,3),('fouille',fouille,3)]:
    for k in range(n):ecrire(f(k),os.path.join(sortie,'voix_%s_%d.wav'%(nom,k+1)))
print('voix dans',os.path.normpath(sortie))
