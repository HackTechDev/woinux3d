"""Compose et synthetise les musiques du jeu Godot. La promenade : un theme calme en sol majeur,
84 battements par minute, 16 mesures (environ 46 s) qui tournent en boucle sans raccord audible.
Une harpe joue les accords en arpeges, une flute la melodie et une basse douce les fondamentales,
dans une petite reverberation. Puis les pistes de la musique dynamique (jeu/musique.gd) : le
village (plus enjoue, avec des percussions legeres), la nuit (lente, en mi mineur), l'hiver (avec
des clochettes) et la grotte (grave, avec des gouttes d'eau et beaucoup d'echo) ; leurs melodies
sont tirees des notes des accords. Ecrit godot/sons/musique_*.ogg (stereo, via ffmpeg).

    python3 scripts/musique.py [dossier de sortie]

La reverberation et les queues des notes sont circulaires : ce qui depasse la fin revient au debut.
"""
import math,os,subprocess,sys,tempfile,wave
import numpy as np
T=44100;BPM=84;B=60/BPM;rng=np.random.default_rng(21)
MESURES=16;N=int(round(MESURES*4*B*T))

def hz(m):return 440*2**((m-69)/12)
def poser(piste,x,debut):
    """Ajoute x a la piste a partir de debut (en secondes), en revenant au debut apres la fin."""
    a=int(round(debut*T));idx=(a+np.arange(len(x)))%len(piste)
    np.add.at(piste,idx,x)

def harpe(m,d=2.4):
    t=np.arange(int(d*T))/T;f=hz(m);x=np.zeros(len(t))
    for k in range(1,9):  # les harmoniques aigues s'eteignent plus vite
        if f*k>12000:break
        x+=np.sin(2*math.pi*f*k*t+rng.uniform(0,6))*(.7**(k-1))*np.exp(-t*(1.6+.9*k))
    return x*np.minimum(1,t/.003)
def flute(m,d):
    t=np.arange(int((d+.25)*T))/T;f=hz(m)
    vib=1+.006*np.sin(2*math.pi*5.2*t)*np.minimum(1,t/.35)
    ph=2*math.pi*np.cumsum(f*vib)/T
    x=np.sin(ph)+.22*np.sin(2*ph)+.07*np.sin(3*ph)
    souffle=np.fft.irfft(np.fft.rfft(rng.normal(0,1,len(t)))*np.exp(-((np.fft.rfftfreq(len(t),1/T)-2*f)/900)**2),len(t))
    x=x+.25*souffle/np.abs(souffle).max()
    env=np.minimum(1,t/.07)*np.clip((d+.25-t)/.25,0,1)*(1-.12*t/(d+.25))
    return x*env
def basse(m,d):
    t=np.arange(int((d+.3)*T))/T;f=hz(m)
    x=np.sin(2*math.pi*f*t)+.15*np.sin(4*math.pi*f*t)
    return x*np.minimum(1,t/.04)*np.clip((d+.3-t)/.3,0,1)*np.exp(-t*.5)

# accords : fondamentale (grave) et notes de l'arpege
ACC={'G':(43,[55,59,62,67,71,74]),'Em':(40,[52,55,59,64,67,71]),'C':(36,[48,55,60,64,67,72]),
     'D':(38,[50,54,57,62,66,69]),'Am':(45,[45,52,57,60,64,69])}
GRILLE=['G','Em','C','D','G','Em','Am','D','C','G','Am','D','Em','C','D','G']
MELODIE=[[(71,1),(74,1),(79,1.5),(76,.5)],[(74,2),(71,1),(None,1)],[(72,1),(76,1),(74,1),(72,1)],[(71,1),(69,2),(None,1)],
         [(67,1),(71,1),(74,1.5),(76,.5)],[(79,2),(76,1),(74,1)],[(72,1),(71,1),(69,1),(72,1)],[(69,3),(None,1)],
         [(76,1.5),(74,.5),(72,1),(76,1)],[(74,2),(71,2)],[(72,1),(69,1),(72,1),(76,1)],[(74,3),(None,1)],
         [(71,1),(74,1),(79,1),(78,1)],[(76,2),(72,1),(74,1)],[(69,1),(71,1),(72,1),(69,1)],[(67,3),(None,1)]]
MOTIF=[0,2,3,4,5,4,3,2]  # croches : monte puis redescend

def composer():
    g,d=np.zeros(N),np.zeros(N)  # gauche, droite
    for i,nom in enumerate(GRILLE):
        t0=i*4*B;fond,notes=ACC[nom]
        for k,j in enumerate(MOTIF):
            x=harpe(notes[j])*.28*(1.1 if k==0 else 1)
            poser(g,x*.8,t0+k*B/2+rng.uniform(0,.008));poser(d,x*.55,t0+k*B/2)
        for k in range(2):
            x=basse(fond,2*B)*.18;poser(g,x,t0+k*2*B);poser(d,x,t0+k*2*B)
        t=t0
        for m,du in MELODIE[i]:
            if m is not None:
                x=flute(m,du*B)*.3;poser(g,x*.55,t);poser(d,x*.75,t)
            t+=du*B
    return g,d
def reverb(x,duree=1.8,part=.22):
    """Reverberation par convolution circulaire avec un bruit qui s'eteint."""
    t=np.arange(int(duree*T))/T
    ri=rng.normal(0,1,len(t))*np.exp(-t*3.5/duree);ri[:int(.02*T)]=0
    r=np.zeros(len(x));r[:len(ri)]=ri
    w=np.fft.irfft(np.fft.rfft(x)*np.fft.rfft(r),len(x))
    w=w/np.abs(w).max()*np.abs(x).max()
    return x+part*w

sortie=sys.argv[1] if len(sys.argv)>1 else os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','godot','sons')
os.makedirs(sortie,exist_ok=True)
def ecrire(g,d,nom):
    m=max(np.abs(g).max(),np.abs(d).max());st=np.stack([g,d],1)/m*.8
    with tempfile.TemporaryDirectory() as tmp:
        wav=os.path.join(tmp,'m.wav')
        with wave.open(wav,'wb') as w:
            w.setnchannels(2);w.setsampwidth(2);w.setframerate(T);w.writeframes((st*32767).astype('<i2').tobytes())
        ogg=os.path.join(sortie,'musique_%s.ogg'%nom)
        subprocess.run(['ffmpeg','-loglevel','error','-y','-i',wav,'-c:a','libvorbis','-q:a','4',ogg],check=True)
    print('musique dans',os.path.normpath(ogg),'(%.1f s)'%(len(g)/T))

g,d=composer();g,d=reverb(g),reverb(d)
ecrire(g,d,'promenade')

# --- pistes de la musique dynamique -----------------------------------------------------------
def clochette(m,d=2.5):
    """Cloche : partiels inharmoniques qui s'eteignent vite (les aigus d'abord)."""
    t=np.arange(int(d*T))/T;f=hz(m);x=np.zeros(len(t))
    for r,a,k in [(1,1,1.2),(2.76,.5,2.5),(5.4,.25,4),(8.93,.12,6)]:
        if f*r<15000:x+=a*np.sin(2*math.pi*f*r*t)*np.exp(-t*k)
    return x*np.minimum(1,t/.002)
def toc(d=.12):
    """Petit bloc de bois : un bruit tres court et une note aigue amortie."""
    t=np.arange(int(d*T))/T
    return (np.sin(2*math.pi*900*t)*.7+rng2.normal(0,.3,len(t)))*np.exp(-t*60)
def goutte(d=.25):
    """Goutte d'eau : une note qui monte tres vite et s'eteint."""
    t=np.arange(int(d*T))/T;f=1200+2400*np.minimum(1,t/.04)
    return np.sin(2*math.pi*np.cumsum(f)/T)*np.exp(-t*25)

def melodie(rg,grille,acc,motifs,haut=12):
    """Une melodie tiree des notes de chaque accord, par petits pas, avec les rythmes donnes."""
    mel=[];prec=None
    for nom in grille:
        notes=sorted(set(n+haut for n in acc[nom][1]))
        rythme=motifs[rg.integers(len(motifs))];mes=[]
        for du in rythme:
            if du<0:mes.append((None,-du));continue
            if prec is None:n=notes[len(notes)//2]
            else:n=min(notes,key=lambda x:abs(x-prec)+rg.uniform(0,4))
            mes.append((n,du));prec=n
        mel.append(mes)
    return mel

def piste(nom,graine,bpm,acc,grille,motifs,arpege=MOTIF,harpe_vol=.28,flute_vol=.3,basse_vol=.18,
          cloches=False,tocs=False,gouttes=False,haut=12,rev=(1.8,.22)):
    global rng2
    rg=np.random.default_rng(graine);rng2=rg
    b=60/bpm;n=int(round(len(grille)*4*b*T));g,d=np.zeros(n),np.zeros(n)
    mel=melodie(rg,grille,acc,motifs,haut)
    for i,ch in enumerate(grille):
        t0=i*4*b;fond,notes=acc[ch]
        if arpege:
            pas=4*b/len(arpege)
            for k,j in enumerate(arpege):
                x=harpe(notes[j])*harpe_vol*(1.1 if k==0 else 1)
                poser(g,x*.8,t0+k*pas+rg.uniform(0,.008),);poser(d,x*.55,t0+k*pas)
        for k in range(2):
            x=basse(fond,2*b)*basse_vol;poser(g,x,t0+k*2*b);poser(d,x,t0+k*2*b)
        t=t0
        for m,du in mel[i]:
            if m is not None:
                if cloches:
                    x=clochette(m+12)*flute_vol*.6;poser(g,x*.7,t);poser(d,x*.6,t)
                if flute_vol>0:
                    x=flute(m,du*b)*flute_vol;poser(g,x*.55,t);poser(d,x*.75,t)
            t+=du*b
        if tocs:
            for k in (1,3):
                x=toc()*.2;poser(g,x*.6,t0+k*b);poser(d,x*.9,t0+k*b)
        if gouttes:
            for _ in range(2):
                x=goutte()*.12;tt=t0+rg.uniform(0,4*b);poser(g,x*rg.uniform(.3,1),tt);poser(d,x*rg.uniform(.3,1),tt)
    g,d=reverb(g,*rev),reverb(d,*rev)
    ecrire(g,d,nom)

ACC2={'C':(36,[48,52,55,60,64,67]),'F':(41,[53,57,60,65,69,72]),'G':(43,[55,59,62,67,71,74]),
      'Am':(45,[45,52,57,60,64,69]),'Em':(40,[52,55,59,64,67,71]),'D':(38,[50,54,57,62,66,69]),
      'Bm':(47,[47,54,59,62,66,71]),'A':(45,[45,52,57,61,64,69]),'B':(47,[47,54,59,63,66,71])}
piste('village',5,108,ACC2,['C','Am','F','G','C','Am','F','G','F','G','Em','Am','F','G','C','C'],
      [[1,1,1,1],[1.5,.5,1,1],[.5,.5,1,.5,.5,1],[2,1,1],[1,1,2]],tocs=True,flute_vol=.32)
piste('nuit',8,60,ACC2,['Em','C','Am','B','Em','C','D','B'],
      [[2,2],[3,-1],[1,1,2],[4]],arpege=[0,2,4,3],harpe_vol=.22,flute_vol=.2,basse_vol=.14,rev=(2.8,.35))
piste('hiver',13,72,ACC2,['D','Bm','G','A','D','Bm','Em','A','G','D','Em','A','D','Bm','G','D'],
      [[1,1,2],[2,2],[1,1,1,1],[3,-1]],cloches=True,flute_vol=.18)
piste('grotte',21,56,ACC2,['Am','Em','Am','F','Am','Em','D','Em'],
      [[4],[2,-2],[3,-1]],arpege=[0,3],harpe_vol=.2,flute_vol=.12,basse_vol=.22,gouttes=True,haut=0,rev=(3.5,.45))
