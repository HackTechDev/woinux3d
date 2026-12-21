"""Genere woinux2_arch.blend : tenue Arch Linux (t-shirt, casquette, bulle) et boucle animee de 4 s.

Logo : logos/archlinux.svg (domaine public ; Arch Linux est une marque de ses auteurs).
"""
import os,sys
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import woinux,tenue
from svg import contours
SYMBOLE=contours(os.path.join(woinux.RACINE,'logos','archlinux.svg'))['path2518']
def logo(n,cx,cy,h,miroir,f):
    P=tenue.caler(SYMBOLE,cx,cy,h)
    if miroir:P=P*[-1,1]+[2*cx,0]
    if n=='Logo_dos':return woinux.patch(n,P,f,'logo',-.6,0,.8)
    return woinux.patch(n,P,f,'logo',.05,.4 if 'casq' in n else .55,.4 if 'casq' in n else .8,dome=.4 if 'casq' in n else .6)
if __name__=='__main__':
    tenue.generer('Arch Linux','woinux_arch','#1793d1','#0f6fa3',logo,lambda hw,dep:tenue.casquette(hw,dep,logo),('I use Arch,','btw'),'#12384c')
