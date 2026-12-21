"""Genere woinux2_impression.blend et .stl : un volume etanche de 100 mm, puis le controle."""
import os,sys
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import woinux,solide
f=os.path.join(woinux.sortie(),'woinux2_impression')
woinux.construire(imp=True)
o=solide.fusionner()
solide.en_mm(o,'Woinux_impression',solide.echelle());solide.scene_mm()
solide.exporter_stl(o,f+'.stl');solide.enregistrer(f+'.blend');solide.controler(f+'.stl')
