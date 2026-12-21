"""Synthetise la bande-son du spectacle, calee sur la choregraphie de spectacle.py (WAV 48 kHz stereo).

Arguments apres -- : fichier de sortie, puis --sans-musique pour ne garder que les bruitages.
"""
import math,os,sys,wave
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import numpy as np
import spectacle as sp
T=48000;IPS=24;rng=np.random.default_rng(3);bus={}
N=int(sp.FIN/IPS*T)
def temps(d):return np.arange(int(d*T))/T
def bande(x,a,b):
    """Filtre passe-bande doux, entre a et b Hz."""
    F=np.fft.rfft(x);f=np.fft.rfftfreq(len(x),1/T)+1e-6
    return np.fft.irfft(F/np.sqrt(1+(a/f)**4)/np.sqrt(1+(f/b)**4),len(x))
def bruit(d,a,b):
    x=bande(rng.normal(0,1,int(d*T)),a,b);return x/np.abs(x).max()
def glisse(f):return np.sin(2*math.pi*np.cumsum(f)/T)
def fondu(x,a=.002,r=.01):
    n,m=int(a*T),int(r*T);x=x.copy();x[:n]*=np.linspace(0,1,n);x[-m:]*=np.linspace(1,0,m);return x
def poser(x,image,gain,piste='bruits',pan=None):
    """Ajoute un son a une image donnee ; par defaut il suit la position de Woinux."""
    if pan is None:pan=max(-.75,min(.75,sp.etat(image)[0].loc['racine'][0]/3))
    b=bus.setdefault(piste,np.zeros((N,2)));i=int((image-1)/IPS*T);n=min(len(x),N-i);a=(pan+1)*math.pi/4
    if n>0:b[i:i+n]+=gain*x[:n,None]*[math.cos(a),math.sin(a)]
# --- bruitages
def sabot(grave=1):
    t=temps(.16);return fondu(.8*glisse((95+70*np.exp(-t*60))*grave)*np.exp(-t*28)+.5*bruit(.16,500*grave,2600*grave)*np.exp(-t*75)+.3*np.sin(2*math.pi*720*grave*t)*np.exp(-t*90))
def boing(h):
    t=temps(.42);f=170+h*620*(t/.42)**.7+22*np.sin(2*math.pi*17*t)*np.exp(-t*3)
    return fondu((glisse(f)+.35*glisse(2*f))*np.exp(-t*5.5),.005,.05)
def reception(p):
    t=temps(.4);return fondu(glisse(52+75*np.exp(-t*26))*np.exp(-t*10)+.45*bruit(.4,90,900)*np.exp(-t*24)+.15*bruit(.4,1500,5000)*np.exp(-t*60))*p
def souffle(d,a,b):
    t=temps(d);e=np.sin(math.pi*t/d)**2;m=np.sin(math.pi*t/d)
    return e*((1-m)*bruit(d,a,a*2.2)+m*bruit(d,b,b*2))
def groin(d=.2,f0=125):
    t=temps(d);f=f0*(1+.35*np.sin(math.pi*t/d))*(1+.03*bruit(d,20,60))
    s=2*((np.cumsum(f)/T)%1)-1;x=bande(s*(.55+.45*np.sin(2*math.pi*31*t))+.5*bruit(d,300,2500),280,1500)
    return fondu(x/np.abs(x).max(),.015,.05)*np.sin(math.pi*t/d)**.5
def tintement():
    t=temps(.9);return fondu(sum(g*np.sin(2*math.pi*f*t)*np.exp(-t*k) for f,g,k in((1568,1,5),(2349,.6,6),(3136,.35,8),(4699,.15,11))),.001,.1)
def elan(a,h):return a+8,a+21,h
EV=[]  # (image, nom), pour le controle
def ev(i,nom,x,g,**k):poser(x,i,g,**k);EV.append((i,nom))
f=sp.MARCHE;k=0
while f<=sp.PIVOT:ev(f,'pas',sabot(1 if k%2 else 1.13),.3+.3*min(1,k/5));f+=sp.CYCLE//2;k+=1
for i in range(1,4):ev(sp.PIVOT+4*i,'petit pas',sabot(1.3),.3)
ev(sp.SALUT+7,'groin',groin(.17),.45);ev(sp.SALUT+13,'groin',groin(.26,140),.5)
for i in(18,25,32):ev(sp.SALUT+i,'geste',souffle(.25,700,2200),.13,pan=-.3)
def saut(a,h,force):
    ev(a+8,'elan',boing(h),.32);ev(a+21,'reception',reception(force),.95)
saut(sp.SAUTS,.42,.8);saut(sp.SAUTS+28,.68,1)
d=(sp.DANSE-13-sp.PIROUETTE)/IPS/2
for i in(0,1):ev(sp.PIROUETTE+6+i*d*IPS,'souffle',souffle(d*1.15,350,1500),.42)
ev(sp.DANSE-6,'reception',reception(.6),.7)
for b in range(16):
    i=sp.DANSE+b*sp.TEMPS
    if b<8:ev(i,'tape',sabot(1.2 if b%2 else 1.05),.34)
    elif b<12:ev(i,'geste',souffle(.22,900,2800),.2,pan=(-.4 if b%2==0 else .4))
    else:ev(i+.2*sp.TEMPS,'elan',boing(.3),.17);ev(i+.8*sp.TEMPS,'reception',reception(.6),.6)
saut(sp.FINAL,.6,1);ev(sp.FINAL+9,'souffle',souffle(.5,400,1700),.4)
ev(sp.FIN-11,'clin d oeil',tintement(),.3,pan=-.15);ev(sp.FIN-9,'groin',groin(.2,135),.4)
# --- petit rythme de danse, 120 bpm
if '--sans-musique' not in sys.argv:
    def note(n):return 440*2**((n-69)/12)
    def pince(n,d,g=5):
        t=temps(d);f=note(n);return fondu((np.sin(2*math.pi*f*t)+.4*np.sin(4*math.pi*f*t)*np.exp(-t*6)+.2*np.sin(6*math.pi*f*t)*np.exp(-t*9))*np.exp(-t*g),.003,.03)
    def basse(n,d):t=temps(d);f=note(n);return fondu(np.tanh(1.6*(np.sin(2*math.pi*f*t)+.3*np.sin(4*math.pi*f*t)))*np.exp(-t*3.2),.004,.03)
    def m(x,b,g,pan=0):poser(x,sp.DANSE+b*sp.TEMPS,g,'musique',pan)
    t=temps(.28);grosse=fondu(glisse(48+110*np.exp(-t*38))*np.exp(-t*11));cy=fondu(bruit(.05,7000,14000)*np.exp(-temps(.05)*80))
    t=temps(.18);clap=fondu(bruit(.18,900,3800)*(np.exp(-t*26)+.6*np.exp(-np.abs(t-.012)*300)))
    air=[72,None,76,79,None,76,74,None,72,None,74,76,None,79,81,None, 84,None,81,79,None,76,79,None,76,None,74,72,74,76,79,None]
    for b in range(16):
        m(grosse,b,.6);m(cy,b+.5,.16,.3)
        if b%2:m(clap,b,.3,-.1)
        r=(36,45,41,43)[b//2%4];m(basse(r,.23),b,.3);m(basse(r+12,.2),b+.5,.2)
    for i,n in enumerate(air):
        if n:m(pince(n,.32),i/2,.17,.25*math.sin(i))
    for n in(48,60,64,67,72,79):poser(pince(n,1.1,3),sp.FINAL+21,.15,'musique',(n-64)/40)
# --- melange : petite salle, niveau, limiteur
mix=sum(bus.values());n=int(.45*T);rev=rng.normal(0,1,(n,2))*np.exp(-np.arange(n)/T*13)[:,None];L=N+n
sale=np.fft.irfft(np.fft.rfft(mix,L,axis=0)*np.fft.rfft(rev/np.sqrt((rev**2).sum(0)),axis=0,n=L),L,axis=0)[:N]
mix=mix+.13*sale;mix=np.tanh(1.25*mix/np.percentile(np.abs(mix),99.95)*.8);mix*=.84/np.abs(mix).max()
mix[-int(.25*T):]*=np.linspace(1,0,int(.25*T))[:,None]
sortie=os.path.abspath(sys.argv[sys.argv.index('--')+1])
with wave.open(sortie,'wb') as w:
    w.setnchannels(2);w.setsampwidth(2);w.setframerate(T);w.writeframes((mix*32767).astype('<i2').tobytes())
# --- controle : chaque bruitage doit faire monter le niveau au bon moment
br=np.abs(bus['bruits']).sum(1);rate=[]
for i,nom in EV:
    a=int((i-1)/IPS*T);av=br[max(0,a-480):a].max() if a>0 else 0;ap=br[a:a+int(.15*T)].max()
    if ap<max(.02,av*1.02):rate.append((round(i,1),nom))
print(f'SON {len(EV)} bruitages, {N/T:.2f} s, crete {np.abs(mix).max():.2f}, sans attaque nette : {rate}')
