"""Synthetise les sons d'ambiance de la foret pour le jeu Godot, dans godot/sons/ :
ambiance_oiseau_<n>.wav (chants courts : merle, mesange, pinson, coucou), ambiance_grenouille_<n>.wav
(coassements), ambiance_chouette_<n>.wav (hululements de hulotte, la nuit), et trois boucles sans raccord audible : ambiance_vent.wav (vent dans les arbres),
ambiance_grillons.wav (grillons la nuit) et ambiance_ruisseau.wav (eau qui coule), et les coups de
tonnerre de l'orage : tonnerre_<n>.wav (proches, avec un claquement, ou lointains, sourds).
Ecrit aussi ambiance_oiseaux.tres, ambiance_grenouilles.tres et tonnerre.tres (AudioStreamRandomizer).
Mono, 44,1 kHz.

    python3 scripts/ambiance.py [dossier de sortie]

Les boucles sont periodiques : le bruit est filtre sur toute sa longueur par FFT et chaque
modulation fait un nombre entier de cycles, la fin rejoint donc le debut.
"""
import math,os,sys,wave
import numpy as np
T=44100;rng=np.random.default_rng(19)
def temps(d):return np.arange(int(d*T))/T
def bande(x,a,b,ordre=4):
    """Filtre passe-bande par FFT (circulaire : un bruit filtre reste periodique)."""
    F=np.fft.rfft(x);f=np.fft.rfftfreq(len(x),1/T)+1e-6
    return np.fft.irfft(F/np.sqrt(1+(a/f)**ordre)/np.sqrt(1+(f/b)**ordre),len(x))
def bruit(d,a,b):return bande(rng.normal(0,1,int(d*T)),a,b)
def silence(d):return np.zeros(int(d*T))
def env(t,d,a=.005,r=.03):return np.minimum(1,t/a)*np.clip((d-t)/r,0,1)
def ecrire(x,chemin,niveau=.7,fondu=True):
    x=x/np.abs(x).max()*niveau
    if fondu:
        n=int(.01*T);x[-n:]*=np.linspace(1,0,n)
    with wave.open(chemin,'wb') as w:
        w.setnchannels(1);w.setsampwidth(2);w.setframerate(T);w.writeframes((x*32767).astype('<i2').tobytes())
def note(d,f0,f1,harm=(1,.25,.08),vib=0,courbe=1):
    """Sifflement d'oiseau : frequence de f0 a f1 (courbe > 1 : change tard), quelques harmoniques."""
    t=temps(d);k=(t/d)**courbe;f=f0+(f1-f0)*k
    if vib:f=f*(1+.04*np.sin(2*math.pi*vib*t))
    ph=2*math.pi*np.cumsum(f)/T
    return sum(a*np.sin((i+1)*ph) for i,a in enumerate(harm))*env(t,d,.004,.02)
def suite(*morceaux):return np.concatenate(morceaux)

# --- oiseaux ---
def merle():
    g=rng.uniform(.95,1.05);m=[]
    for f0,f1,d in [(1700,2300,.12),(2300,1900,.1),(2600,2100,.14),(1500,1800,.18),(2900,3300,.06),(3300,2700,.08)]:
        m+= [note(d,f0*g,f1*g,vib=rng.uniform(20,40)),silence(rng.uniform(.03,.07))]
    return suite(*m)
def mesange():
    g=rng.uniform(.95,1.05);m=[]
    for _ in range(4):m+=[note(.09,5200*g,5000*g,(1,.1)),silence(.05),note(.13,3600*g,3500*g,(1,.1)),silence(.09)]
    return suite(*m)
def pinson():
    g=rng.uniform(.95,1.05);m=[]
    for i in range(9):m+=[note(.045,4200*g-i*90,3400*g-i*90,(1,.15)),silence(.025)]
    m+=[note(.09,3000*g,4300*g,(1,.2)),silence(.02),note(.18,4300*g,2400*g,(1,.2),courbe=2)]
    return suite(*m)
def coucou():
    g=rng.uniform(.97,1.03);m=[]
    for _ in range(2):m+=[note(.2,690*g,670*g,(1,.12,.03)),silence(.12),note(.32,560*g,540*g,(1,.12,.03)),silence(.5)]
    return suite(*m)

# --- grenouille : trains d'impulsions graves resonnant vers 500 Hz ---
def coassement():
    g=rng.uniform(.85,1.15);m=[]
    for _ in range(rng.integers(2,4)):
        d=rng.uniform(.25,.4);t=temps(d)
        cadence=rng.uniform(22,32)
        impulsions=np.maximum(0,np.sin(2*math.pi*cadence*t))**4  # impulsions douces, sans clic
        porteuse=np.sin(2*math.pi*480*g*t)+.6*np.sin(2*math.pi*960*g*t)+.3*np.sin(2*math.pi*1450*g*t)
        x=bande(impulsions*porteuse+.05*rng.normal(0,1,len(t)),200,2500)*env(t,d,.02,.08)
        m+=[x,silence(rng.uniform(.15,.3))]
    return suite(*m)

# --- boucles ---
def vent(d=12.0):
    t=temps(d)
    x=bruit(d,150,1100)*.8+bruit(d,900,3500)*.15  # souffle et bruissement des feuilles
    rafales=.55+.3*np.sin(2*math.pi*2*t/d)+.15*np.sin(2*math.pi*5*t/d+1)  # cycles entiers
    bruissement=1+.25*np.sin(2*math.pi*37*t/d)
    return x*rafales*bruissement
def grillons(d=6.0):
    t=temps(d);x=np.zeros(len(t))
    for porteuse,cadence,phase,gain in [(4600,2.5,0,1),(4300,2.0,.2,.7),(4900,3.0,.37,.5)]:
        c=np.zeros(len(t))
        n=int(round(cadence*d))  # nombre entier de chants dans la boucle
        for i in range(n):
            debut=(i/cadence+phase)%d
            for p in range(3):  # trois impulsions par chant
                a=int((debut+p*.035)*T)%len(t);l=int(.022*T)
                idx=(a+np.arange(l))%len(t)
                c[idx]+=np.sin(np.linspace(0,math.pi,l))
        x+=gain*c*np.sin(2*math.pi*porteuse*t)
    return x
def ruisseau(d=10.0):
    t=temps(d)
    x=bruit(d,250,5000)*.5+bruit(d,80,400)*.4  # eau et grondement
    x=x*(1+.2*np.sin(2*math.pi*7*t/d))
    for _ in range(int(d*14)):  # bulles et clapotis
        d0=rng.uniform(.015,.05);f0=rng.uniform(500,1800)
        b=note(d0,f0,f0*rng.uniform(1.3,1.8),(1,))*rng.uniform(.1,.35)
        a=int(rng.uniform(0,d)*T);idx=(a+np.arange(len(b)))%len(t)
        x[idx]+=b
    return x

# --- chouette hulotte : « hou... hou-hou-houuu », grave et souffle ---
def hulotte():
    g=rng.uniform(.93,1.07);m=[]
    def hou(d,f0,f1):
        t=temps(d);x=note(d,f0*g,f1*g,(1,.18,.05),vib=6,courbe=1.5)*np.sin(math.pi*np.clip(t/d,0,1))**.6
        return x+.06*bande(rng.normal(0,1,len(t)),f0*g*.8,f0*g*2.5)*env(t,d,.05,.1)
    m+=[hou(.55,470,430),silence(.9),hou(.16,500,480),silence(.12),hou(.18,520,490),silence(.15),hou(1.1,510,420)]
    return suite(*m)

def randomizer(chemin,fichiers,hauteur,volume):
    lignes=['[gd_resource type="AudioStreamRandomizer" format=3]','']
    for i,f in enumerate(fichiers):lignes.append('[ext_resource type="AudioStream" path="res://sons/%s" id="%d_son"]'%(f,i+1))
    lignes+=['','[resource]','random_pitch = %s'%hauteur,'random_volume_offset_db = %s'%volume,'streams_count = %d'%len(fichiers)]
    for i in range(len(fichiers)):lignes.append('stream_%d/stream = ExtResource("%d_son")'%(i,i+1))
    open(chemin,'w').write('\n'.join(lignes)+'\n')

sortie=sys.argv[1] if len(sys.argv)>1 else os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','godot','sons')
os.makedirs(sortie,exist_ok=True)
oiseaux=[]
for k,f in enumerate([merle,mesange,pinson,coucou]):
    n='ambiance_oiseau_%d.wav'%(k+1);ecrire(f(),os.path.join(sortie,n),.6);oiseaux.append(n)
grenouilles=[]
for k in range(3):
    n='ambiance_grenouille_%d.wav'%(k+1);ecrire(coassement(),os.path.join(sortie,n),.6);grenouilles.append(n)
randomizer(os.path.join(sortie,'ambiance_oiseaux.tres'),oiseaux,1.06,2.0)
randomizer(os.path.join(sortie,'ambiance_grenouilles.tres'),grenouilles,1.1,3.0)
for n,f in [('vent',vent),('grillons',grillons),('ruisseau',ruisseau)]:
    ecrire(f(),os.path.join(sortie,'ambiance_%s.wav'%n),.6,fondu=False)
chouettes=[]
for k in range(2):
    n='ambiance_chouette_%d.wav'%(k+1);ecrire(hulotte(),os.path.join(sortie,n),.55);chouettes.append(n)
randomizer(os.path.join(sortie,'ambiance_chouettes.tres'),chouettes,1.05,2.0)
# tonnerre : son propre generateur, pour ne rien changer aux sons d'avant
rng=np.random.default_rng(88)
def tonnerre(proche,d=6.0):
    """Un claquement (bruit large, tres court) si l'orage est proche, puis un grondement : bruit
    grave module par des roulements au hasard, qui s'eteint lentement."""
    t=temps(d);x=np.zeros(len(t))
    if proche:
        c=bruit(.35,300,6000)*np.exp(-temps(.35)*14);x[:len(c)]+=c*1.6
    g=bruit(d,25,280 if proche else 150)
    roul=np.zeros(len(t))
    for _ in range(9):
        a=rng.uniform(.05,d*.6);l=rng.uniform(.3,1.4)
        roul+=rng.uniform(.4,1)*np.exp(-((t-a)/l)**2)
    roul+=.25
    attaque=np.minimum(1,t/(.04 if proche else .5))
    x+=g*roul*attaque*np.exp(-t*(.55 if proche else .7))
    n=int(.3*T);x[-n:]*=np.linspace(1,0,n)
    return x
tonnerres=[]
for k,proche in enumerate([True,True,False,False]):
    n='tonnerre_%d.wav'%(k+1);ecrire(tonnerre(proche),os.path.join(sortie,n),.9 if proche else .7);tonnerres.append(n)
randomizer(os.path.join(sortie,'tonnerre.tres'),tonnerres,1.05,2.0)
print('ambiance dans',os.path.normpath(sortie))
