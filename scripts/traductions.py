"""Collecte les textes du jeu Godot a traduire et met a jour les traductions (gettext).

Le francais est la langue du jeu : les textes francais servent d'identifiants (msgid). Ce script
les cherche dans les scenes (.tscn : text, tooltip_text, invites, listes de commandes...), les
scripts (.gd : chaines francaises, dont celles passees a tr()) et les ressources du jeu (.tres :
nom, description, fiche...). Il ecrit godot/traductions/woinux.pot, puis met a jour chaque
godot/traductions/<langue>.po en gardant les traductions deja faites ; les textes nouveaux y
arrivent vides (le jeu les montre alors en francais) et les textes disparus sont retires.

    python3 scripts/traductions.py            # met a jour woinux.pot et les .po
    python3 scripts/traductions.py --verifier # liste les textes sans traduction (code 1 s'il y en a)

Les .po s'ouvrent avec Poedit ou tout editeur de texte. Godot les charge directement
(Projet > Parametres du projet > Localisation).
"""
import glob,os,re,sys

RACINE=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','godot')
DOSSIER=os.path.join(RACINE,'traductions')
ACCENTS='àâçéèêëîïôûùüœÀÂÇÉÈÊËÎÏÔÛÙÜŒ'
# proprietes de scene qui ne sont jamais des textes affiches
CLES_IGNOREES={'resource_name','name','animation','bone_name','bus','shape','theme_type_variation','draw_pass_1',
    'scene','path','action','sorte','id','groupe','curseur','valeur','root_node','lecteur'}
# textes qui ressemblent a du francais mais n'en sont pas (identifiants)
IGNORES={'Woinux','Tux','GDScript','Master','Partie','Numero','Piece','Paquet','Rayon','Interaction','Portee','Declencheurs',
    'Liens','Clignements','Sols','Relief','Inactivite','Animations','Camera','Interface','Accessibilite','Qualite','Mouille',
    'Oeil','Pupille','Reflet','Paupiere','Arcade','Narine','Defense','Defenses','Soleil','Ciel','Nuages','Etoiles filantes',
    'Zones boueuses','Compagnon','Frissons','Ondes','Assise','Aucun','Arc-en-ciel'}

def francais(t):
    """Une chaine qui ressemble a un texte affiche (et pas a un chemin, une action, un noeud)."""
    if not t or t in IGNORES or not re.search('[a-z'+ACCENTS+']',t):return False
    if re.search(r'res://|user://|uid://|\.(gd|tscn|tres|png|wav|ogg|glb|cfg)\b|^[a-z0-9_]+$|^[A-Z][a-z]+[A-Z]\w*$|^[A-Z][\w]*_\w*$|\\\\|%[sd]_|^\w+/\w+',t):
        return False
    return ' ' in t.strip() or bool(re.search('['+ACCENTS+']',t)) or t[:1].isupper()

def desechapper(s):
    """Enleve les echappements d'une chaine GDScript (\\u00a0, \\", \\\\, \\')."""
    return re.sub(r'\\(u[0-9a-fA-F]{4}|.)',lambda m:chr(int(m.group(1)[1:],16)) if len(m.group(1))==5 else {'n':'\n','t':'\t'}.get(m.group(1),m.group(1)),s)

def chaines(texte):
    return [desechapper(s) for s in re.findall(r'(?<![\^&])"((?:[^"\\]|\\.)*)"',texte)]

def ajouter(d,s,ref,ctx=''):
    d.setdefault((ctx,s),[]).append(ref)

def collecter():
    d={}
    for f in sorted(glob.glob(os.path.join(RACINE,'**','*.tscn'),recursive=True)):
        r=os.path.relpath(f,RACINE)
        if r.startswith(('decor/','lieux/modeles','personnage/','addons/','tests/')):continue
        texte=open(f,encoding='utf-8').read()
        # une valeur peut tenir sur plusieurs lignes (texte avec retours a la ligne)
        for m in re.finditer(r'^([\w/]+) = ((?:"(?:[^"\\]|\\.)*"|[^\n"])*)',texte,re.M):
            k,v=m.groups();ref='%s:%d'%(r,texte.count('\n',0,m.start())+1)
            if k in CLES_IGNOREES or k.endswith(('/id','/stream','_name')) or 'NodePath' in v or v.startswith(('&','^')):continue
            liste=chaines(v)
            if k=='commandes':  # paires (action, ce qu'elle fait) : seul le second est un texte
                for s2 in liste[1::2]:ajouter(d,s2,ref)
                continue
            for s2 in liste:
                if francais(s2):ajouter(d,s2,ref)
    for f in sorted(glob.glob(os.path.join(RACINE,'*.gd'))+glob.glob(os.path.join(RACINE,'jeu','**','*.gd'),recursive=True)):
        r=os.path.relpath(f,RACINE)
        for i,l in enumerate(open(f,encoding='utf-8')):
            L=l.strip()
            if L.startswith(('#','@export_group','@export_subgroup','@export_category','print(','push_')):continue
            ref='%s:%d'%(r,i+1)
            code,_,remarque=L.partition(' # ')
            if 'traduire' in remarque:  # ligne marquee : toutes ses chaines sont des textes
                for s2 in chaines(code):
                    if re.search('[A-Za-z'+ACCENTS+']',s2) and '_' not in s2:ajouter(d,s2,ref)
                continue
            for m in re.finditer(r'tr\(\[([^\]]*)\]\[[^\]]*\],\s*"(\w+)"\)',code):  # tr(["N", "E"...][i], "ctx")
                for s2 in chaines(m.group(1)):ajouter(d,s2,ref,m.group(2))
            code=re.sub(r'tr\(\[[^\]]*\]\[[^\]]*\],\s*"\w+"\)','',code)
            for m in re.finditer(r'\btr\("((?:[^"\\]|\\.)*)",\s*"(\w+)"\)',code):  # avec contexte
                ajouter(d,desechapper(m.group(1)),ref,m.group(2))
            code=re.sub(r'\btr\("(?:[^"\\]|\\.)*",\s*"\w+"\)','',code)
            for m in re.finditer(r'\btr\("((?:[^"\\]|\\.)*)"\)',code):  # tout ce qui passe par tr()
                ajouter(d,desechapper(m.group(1)),ref)
            code=re.sub(r'\btr\("(?:[^"\\]|\\.)*"\)','',code)
            # arguments qui sont des noms (noeuds, actions, signaux, cles...), pas des textes
            code=re.sub(r'\b(get_node|get_node_or_null|has_node|find_child|find_children|has_method|is_action\w*|connect|emit_signal|call|set_shader_parameter|get_value|set_value|has_section_key|get_bus_index|is_class|get_meta|set_meta|has_signal|has_animation|play)\([^)]*\)','',code)
            code=re.sub(r'\.name = "[^"]*"','',code)
            for s2 in chaines(code):
                if francais(s2) and not re.fullmatch(r'\w*(%d|\*|\d)\w*|[\w ]*=',s2):
                    ajouter(d,s2,ref)
    # noms des animations de Woinux, montres dans le titre (« Woinux : Marcher »)
    for f in sorted(glob.glob(os.path.join(RACINE,'personnage','animations','*.tres'))):
        for i,l in enumerate(open(f,encoding='utf-8')):
            m=re.match(r'^resource_name = "(.*)"$',l.strip())
            if m:ajouter(d,m.group(1),'%s:%d'%(os.path.relpath(f,RACINE),i+1))
    for f in sorted(glob.glob(os.path.join(RACINE,'jeu','**','*.tres'),recursive=True)):
        r=os.path.relpath(f,RACINE)
        for i,l in enumerate(open(f,encoding='utf-8')):
            m=re.match(r'^(nom|description|fiche|prefixe|objet|titre|texte|libelle|merci|activite|detail|symbole|public|explication|texte_retour|texte_chaque_jour) = "(.*)"$',l.strip())
            if m and francais(m.group(2)):ajouter(d,deschapper(m.group(2)),'%s:%d'%(r,i+1))
            # reponses des questions (Question) : reponses = PackedStringArray("...", "...")
            m=re.match(r'^reponses = PackedStringArray\((.*)\)$',l.strip())
            if m:
                for x in re.findall(r'"((?:[^"\\]|\\.)*)"',m.group(1)):
                    if francais(x):ajouter(d,deschapper(x),'%s:%d'%(r,i+1))
            # contenu des fichiers du terminal (SystemeFichiers) : "/chemin": "texte"
            m=re.match(r'^"/[^"]*": "(.*)",?$',l.strip())
            if m and francais(m.group(1)):ajouter(d,deschapper(m.group(1)),'%s:%d'%(r,i+1))
    return d

def deschapper(s):return re.sub(r'\\(.)',lambda m:{'n':'\n','t':'\t'}.get(m.group(1),m.group(1)),s)
def echapper(s):return s.replace('\\','\\\\').replace('"','\\"').replace('\n','\\n')
def lire_po(chemin):
    t={}
    if not os.path.exists(chemin):return t
    ctx,mid,mstr,champ='',None,None,None
    def fin():
        if mid is not None and mid!='':t[(ctx,mid)]=mstr
    for l in open(chemin,encoding='utf-8'):
        l=l.rstrip('\n')
        if l.startswith('msgctxt '):
            fin();ctx,mid,mstr,champ=l[9:-1],None,None,'ctx'
        elif l.startswith('msgid '):
            if champ!='ctx':fin();ctx=''
            mid,mstr,champ=l[7:-1],None,'id'
        elif l.startswith('msgstr '):mstr,champ=l[8:-1],'str'
        elif l.startswith('"') and champ=='id':mid+=l[1:-1]
        elif l.startswith('"') and champ=='str':mstr+=l[1:-1]
        elif not l.strip():
            fin();ctx,mid,mstr,champ='',None,None,None
    fin()
    return {(c,desechapper(m)):desechapper(s) for (c,m),s in t.items()}

def ecrire(chemin,d,traductions,langue):
    with open(chemin,'w',encoding='utf-8') as f:
        f.write('# Textes du jeu Woinux (Godot). Fichier mis a jour par scripts/traductions.py.\n')
        f.write('msgid ""\nmsgstr ""\n"Content-Type: text/plain; charset=UTF-8\\n"\n')
        f.write('"Language: %s\\n"\n'%langue if langue else '"Language: \\n"\n')
        for (ctx,s),refs in d.items():
            f.write('\n#: %s\n'%' '.join(refs[:4]))
            if ctx:f.write('msgctxt "%s"\n'%ctx)
            f.write('msgid "%s"\nmsgstr "%s"\n'%(echapper(s),echapper(traductions.get((ctx,s),'') if traductions is not None else '')))

if __name__=='__main__':
    d=collecter()
    os.makedirs(DOSSIER,exist_ok=True)
    ecrire(os.path.join(DOSSIER,'woinux.pot'),d,None,'')
    manquants=0
    for po in sorted(glob.glob(os.path.join(DOSSIER,'*.po'))):
        langue=os.path.basename(po)[:-3];t=lire_po(po)
        vides=[k for k in d if not t.get(k)]
        manquants+=len(vides)
        if '--verifier' in sys.argv:
            for c,s in vides:print('%s : sans traduction : %s%s'%(langue,'[%s] '%c if c else '',s))
        else:
            ecrire(po,d,t,langue)
        print('%s : %d textes, %d sans traduction'%(langue,len(d),len(vides)))
    if not glob.glob(os.path.join(DOSSIER,'*.po')):print('%d textes dans woinux.pot'%len(d))
    sys.exit(1 if '--verifier' in sys.argv and manquants else 0)
