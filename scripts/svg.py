"""Lecture des contours du SVG : matrices de transformation et points des chemins."""
import re
import xml.etree.ElementTree as E
import numpy as np

def MM(s):
    m=np.eye(3)
    for n,a in re.findall(r'(\w+)\(([^)]*)\)',s or ''):
        a=[float(x) for x in re.split('[ ,]+',a.strip())]
        t=np.eye(3)
        if n=='translate': t[0,2]=a[0]; t[1,2]=a[1] if len(a)>1 else 0
        elif n=='matrix': t[:2]=np.array(a).reshape(3,2).T
        elif n=='scale': t[0,0]=a[0]; t[1,1]=a[-1]
        else: print('??',n)
        m=m@t
    return m
def pts(d):
    tk=re.findall(r'[a-zA-Z]|[-+]?[\d.]+(?:e[-+]?\d+)?',d);i=0;p=np.zeros(2);s=p;out=[];c=None
    def f():
        nonlocal i; i+=1; return float(tk[i-1])
    while i<len(tk):
        if tk[i].isalpha(): c=tk[i];i+=1
        if c in'zZ': p=s; continue
        rel=c.islower();b=p if rel else np.zeros(2);C=c.upper()
        if C=='M': p=b+[f(),f()];s=p;out.append(p);c='l' if rel else 'L'
        elif C=='L': p=b+[f(),f()];out.append(p)
        elif C=='H': p=np.array([f()+(p[0] if rel else 0),p[1]]);out.append(p)
        elif C=='V': p=np.array([p[0],f()+(p[1] if rel else 0)]);out.append(p)
        elif C=='C':
            q=[b+[f(),f()] for _ in range(3)]
            for t in np.linspace(.1,1,10): out.append((1-t)**3*p+3*t*(1-t)**2*q[0]+3*t*t*(1-t)*q[1]+t**3*q[2])
            p=q[2]
        elif C=='A':
            f();f();f();f();f();p=b+[f(),f()];out.append(p)
        else: print('??',c);break
    return np.array(out)
def contours(fichier):
    """Renvoie {id du chemin: points}, en coordonnees du document (px, y vers le bas)."""
    formes={}
    def walk(e,m):
        for c in e:
            t=c.tag.split('}')[-1]
            if t not in('g','path'):continue
            k=m@MM(c.get('transform'))
            if t=='g':walk(c,k)
            else:formes[c.get('id')]=(k[:2,:2]@pts(c.get('d')).T).T+k[:2,2]
    walk(E.parse(fichier).getroot(),np.eye(3))
    return formes
