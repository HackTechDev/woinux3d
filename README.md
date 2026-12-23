# Woinux

Woinux est une mascotte mi-manchot, mi-sanglier : la silhouette de Tux, avec un groin, des défenses, une bouche aux crocs pointus, des sabots fendus et une queue en bataille.

**Jouer** : [dans le navigateur](https://hacktechdev.github.io/woinux3d/) · [télécharger pour Linux ou Windows](https://github.com/HackTechDev/woinux3d/releases/latest) (une promenade en forêt avec Woinux, voir [Godot](#godot)).

| Dessin d'origine | Modèle 3D |
|:---:|:---:|
| <img src="woinux2.svg" width="380" alt="Dessin vectoriel de Woinux, vu de face"> | <img src="images/woinux_3d.png" width="380" alt="Modèle 3D de Woinux, vu de trois quarts"> |

## Galerie

Chaque image renvoie au fichier correspondant.

| Rotation | Spectacle animé | Version à poils |
|:---:|:---:|:---:|
| [<img src="images/woinux_rotation.gif" width="260" alt="Woinux qui fait un tour complet sur lui-même">](woinux2.blend) | [<img src="images/woinux_spectacle.gif" width="260" alt="Woinux qui marche, salue, saute, tourne et danse">](videos/woinux_spectacle.mp4) | [<img src="images/poils_face.png" width="260" alt="Woinux couvert d'un pelage brun">](woinux2_poils.blend) |
| **Gaulois** | **Noël** | **Au travail** |
| [<img src="images/pose_gaulois.png" width="260" alt="Woinux avec un casque gaulois ailé">](woinux2_poses.blend) | [<img src="images/pose_noel.png" width="260" alt="Woinux avec un bonnet de Noël">](woinux2_poses.blend) | [<img src="images/pose_portable.png" width="260" alt="Woinux assis devant un ordinateur portable">](woinux2_poses.blend) |
| **À imprimer** | **Variantes à imprimer** | **Crête de soies** |
| [<img src="images/woinux_impression.png" width="260" alt="Version à imprimer, en gris uni">](woinux2_impression.stl) | [<img src="images/woinux_variantes.png" width="260" alt="Porte-clés, tirelire vue de dos et son bouchon">](variantes) | [<img src="images/poils_dos.png" width="260" alt="Crête de soies sombres sur le dos">](woinux2_poils.blend) |
| **Tenue Arch Linux** | **Tenue FreeBSD** | **Tenue NetHack** |
| [<img src="images/woinux_arch.gif" width="260" alt="Woinux en t-shirt et casquette Arch Linux saute, cligne de l'œil et dit : I use Arch, btw">](woinux2_arch.blend) | [<img src="images/woinux_freebsd.gif" width="260" alt="Woinux en t-shirt rouge à l'orbe cornu de FreeBSD, avec des cornes rouges, saute et dit : The Power to Serve">](woinux2_freebsd.blend) | [<img src="images/woinux_nethack.gif" width="260" alt="Woinux en tunique couleur parchemin au logo NetHack et casque de fer saute et dit : Welcome to NetHack!">](woinux2_nethack.blend) |

## Fichiers

| Fichier | Contenu |
|---|---|
| [`woinux2.svg`](woinux2.svg) | Dessin vectoriel d'origine (Inkscape) |
| [`woinux2.blend`](woinux2.blend) | Modèle 3D en couleurs, avec caméra et éclairage |
| [`woinux2_anime.blend`](woinux2_anime.blend) | Modèle articulé, avec trois animations |
| [`woinux2_spectacle.blend`](woinux2_spectacle.blend) | Spectacle animé de 20 secondes |
| [`videos/woinux_spectacle.mp4`](videos/woinux_spectacle.mp4) | Vidéo du spectacle avec le son, 640 × 480 px |
| [`sons/woinux_spectacle.ogg`](sons/woinux_spectacle.ogg) | Bande-son du spectacle |
| [`woinux2_arch.blend`](woinux2_arch.blend) | Tenue Arch Linux animée, boucle de 4 secondes |
| [`woinux2_freebsd.blend`](woinux2_freebsd.blend) | Tenue FreeBSD animée, boucle de 4 secondes |
| [`woinux2_nethack.blend`](woinux2_nethack.blend) | Tenue NetHack animée, boucle de 4 secondes |
| [`godot/`](godot) | Projet Godot 4.7 : Woinux enchaîne tous ses mouvements, avec le son |
| [`woinux2_poses.blend`](woinux2_poses.blend) | Trois poses avec accessoires |
| [`woinux2_poils.blend`](woinux2_poils.blend) | Version à poils |
| [`woinux2_impression.stl`](woinux2_impression.stl) | Version à imprimer en 3D |
| [`woinux2_impression.blend`](woinux2_impression.blend) | Version à imprimer, modifiable dans Blender |
| [`woinux2_multicolore.3mf`](woinux2_multicolore.3mf) | Version à imprimer en couleurs, une pièce par couleur |
| [`logos/`](logos) | Logos utilisés par les tenues (voir leurs droits plus bas) |
| [`scripts/`](scripts) | Scripts qui génèrent les modèles et les images |
| [`IMPROVEMENTS.md`](IMPROVEMENTS.md) | Idées d'amélioration, faites ou à faire |

## Modèle 3D

| Profil | Dos |
|:---:|:---:|
| <img src="images/woinux_profil.png" width="380" alt="Woinux vu de côté"> | <img src="images/woinux_dos.png" width="380" alt="Woinux vu de dos"> |

Le modèle a été créé avec Blender 5.2.1. Chaque partie du corps est un objet séparé, rattaché à l'objet `Woinux` : il suffit de déplacer celui-ci pour bouger tout le personnage. La scène est prête pour un rendu (F12).

La bouche, creusée sous le groin, est ouverte par défaut. Les pièces de la bouche (ventre, paroi, lèvres, langue et dents) ont une clé de forme `Fermee` : à 1, les lèvres se rejoignent en un trait souriant (panneau *Données de l'objet* > *Clés de forme*, ou dans une animation).

### Animations

`woinux2_anime.blend` ajoute un squelette, des paupières et trois animations à 24 images/s : `Repos` (respiration et clignements), `Saluer` et `Marcher` (sur place, en boucle). `Saluer` est active à l'ouverture. Pour en changer, coupez-la dans l'éditeur NLA et activez la piste voulue sur le squelette et les deux paupières.

### Spectacle

Dans `woinux2_spectacle.blend`, Woinux entre en marchant, salue, saute deux fois, fait une pirouette, danse puis termine par un clin d'œil. Des repères sur la frise indiquent chaque numéro. La chorégraphie est décrite dans [`scripts/spectacle.py`](scripts/spectacle.py).

Les bruitages et le rythme de la danse sont entièrement synthétisés par [`scripts/son.py`](scripts/son.py), sans aucun enregistrement extérieur : ils suivent la même licence que le reste. L'option `--sans-musique` ne garde que les bruitages.

### Godot

Le dossier [`godot/`](godot) est un projet Godot 4.7. Ouvrez-le dans Godot (*Importer*, puis choisir `godot/project.godot`) et lancez-le avec F5. Woinux se promène dans une clairière des Ardennes en fin d'après-midi : collines boisées d'épicéas et de feuillus, herbe et fleurs qui ondulent au vent, mare aux nénuphars, tronc couché, souche entourée d'amanites, chemin qui s'enfonce dans la forêt, lucioles, et un panneau qui indique Arch Linux, FreeBSD et NetHack.

<img src="images/woinux_godot.png" width="480" alt="Woinux dans la clairière, devant le panneau indicateur, la souche aux amanites et la forêt">

Au lancement, Woinux enchaîne en boucle tous ses mouvements : `Repos`, `Saluer`, `Marcher` puis le `Spectacle` avec sa bande-son.

| Touches | Action |
|---|---|
| Z / S | avancer / reculer |
| Maj (maintenue en avançant) | courir |
| C | glisser sur le ventre (C ou S pour se relever) |
| N | carnet de nature |
| T | planter un gland du panier devant Woinux |
| Tab | carte de la forêt |
| O | mode photo : caméra libre, poses, filtres, flou de profondeur |
| F2 | deux joueurs : Tux se mène avec I J K L (U pour sauter) ou à la manette |
| A / W | allure de marche plus rapide / plus lente (Tortue, Hérisson, Sanglier, Lièvre) ; le curseur *Vitesse*, à droite de l'écran, la règle aussi à la souris |
| Espace | sauter (en courant, Woinux franchit le tronc couché) |
| F | fouiller la terre avec le groin |
| G | garde-robe : choisir une tenue gagnée et un chapeau (Échap pour fermer) |
| F12 ou Impr. écran | photo sans l'interface |
| Échap | menu : Jouer (ou Continuer), Nouvelle partie, Spectacle, Commandes, Réglages, Quitter |
| M | changer le temps : pluie, brume, neige, beau temps |
| R | Spectacle en rythme (← ↓ ↑ → en mesure ; R de nouveau pour arrêter) |
| E | agir, près d'un objet : renifler une amanite, s'asseoir sur la souche, lire le panneau, faire des ronds dans la mare, se rouler dans la bauge, troquer à l'étal du village, jouer à cache-cache au pied de l'arbre de l'écureuil |
| Q / D | tourner à gauche / à droite |
| ← / → | faire tourner la caméra autour de Woinux |
| ↑ / ↓ | monter / baisser la caméra |
| clic droit maintenu + souris | tourner autour de Woinux, monter ou baisser la caméra |
| molette | approcher / éloigner la caméra |
| 1 à 4 | jouer un seul mouvement (Repos, Saluer, Marcher, Spectacle) ; en promenade, 2 salue sans s'arrêter |
| 0 | ramener Woinux au centre et relancer l'enchaînement |
| P | pause |

Les lettres suivent le clavier (Z est la touche marquée Z, en AZERTY comme ailleurs) ; les chiffres marchent sans Maj, et aussi sur le pavé numérique. Toutes ces touches se changent dans *Projet > Paramètres du projet > Contrôles* (actions `avancer`, `reculer`, `courir`, `vitesse_plus`, `vitesse_moins`, `glisser`, `carnet`, `planter`, `carte`, `deux_joueurs`, `j2_*`, `mode_photo`, `tourner_gauche`, `tourner_droite`, `camera_*` (dont `camera_souris`, `camera_approcher` et `camera_eloigner` pour la souris), `sauter`, `interagir`, `fouiller`, `danser`, `rythme_*`, `meteo`, `garde_robe`, `menu`, `photo`, `mouvement_1` à `mouvement_4`, `enchainement`, `pause`) ; l'aide affichée à l'écran suit. Woinux suit le relief : il ralentit en montée, accélère en descente et se penche avec la pente (réglages du groupe *Relief* du nœud `Scene`). Il bute sur les arbres, les rochers, le tronc et le panneau, et patauge dans la mare et le ruisseau. La caméra vise toujours Woinux, ne passe pas sous les collines et se glisse devant un arbre qui le cacherait (les arbres sont sur la couche de collision 3 ; le réglage *camera_obstacles* du nœud `Scene` choisit les couches à éviter).

**Dans la partie :**

- **Cueillette** : glands, châtaignes et truffes sont cachés dans l'herbe au pied des feuillus ; Woinux les ramasse en passant dessus, et le panier s'affiche en haut à droite.
- **Fouiller** : avec F, Woinux fouille la terre ; il déterre parfois une truffe, une fois sur deux sous les chênes (les feuillus), rarement ailleurs. Un trou déjà creusé ne donne plus rien. Les chances se règlent dans le nœud `Fouille`.
- **Quêtes des tenues** : chaque direction du panneau mène à un coin de la forêt où attendent deux pièces d'une tenue (Arch Linux, FreeBSD, NetHack), sous un rayon de lumière. Toutes les pièces trouvées, Woinux porte la tenue.
- **Chasse aux lucioles** : l'heure tourne (affichée en haut à droite) ; il faut attraper dix lucioles avant 21 h. Elles s'écartent quand Woinux approche, et les plus hautes s'attrapent en sautant. Le nœud `Journee` règle l'heure de départ et la vitesse du temps, `ChasseLucioles` le nombre de lucioles, l'objectif et l'heure de la nuit.
- **Course contre la montre** : neuf fanions font une boucle dans la forêt. Le chrono part au fanion *Départ* ; le prochain fanion à franchir est orange, sous un rayon de lumière. Le meilleur temps est gardé d'une partie à l'autre. Dans `jeu/course.tscn`, ajouter, déplacer ou réordonner les fanions change le parcours (`outils/placer_course.gd` le recrée).
- **Spectacle en rythme** : avec R, Woinux danse le Spectacle et des notes descendent vers une ligne ; il faut presser la flèche indiquée au bon moment, sur les pas, les sauts et les gestes. Les points et le record s'affichent à la fin. Les instants et les touches des notes se modifient dans le nœud `Interface/Rythme`.
- **Jour et nuit** : le soleil se lève vers 6 h à l'est et se couche vers 20 h 30 à l'ouest ; le ciel rougit au couchant, puis les étoiles, la lune et les lucioles s'allument. Le nœud `Ciel` règle les heures, la hauteur du soleil et les degrés de couleur du ciel et de la lumière (un dégradé de minuit à minuit, modifiable dans l'inspecteur) ; *arretee* dans `Journee` fige l'heure.
- **Météo** : avec M, il se met à pleuvoir (le sol se mouille, des flaques se forment, des ronds couvrent la mare), puis vient la brume, puis la neige (le sol blanchit et Woinux met son bonnet de Noël). La brume revient d'elle-même le matin. Le nœud `Meteo` règle les durées, le brouillard et la lumière de chaque temps ; `jeu/flaques.tscn` place les flaques.
- **Animaux** : des papillons volettent sur les fleurs, des rouges-gorges picorent et s'envolent à l'approche de Woinux, une grenouille coasse sur un nénuphar et plonge, un écureuil grimpe dans son feuillu, et de temps en temps un Tux traverse la clairière en se dandinant et salue Woinux de l'aileron. Ils sont rangés dans `jeu/animaux.tscn` (à déplacer ou dupliquer) ; leurs modèles, faits de formes simples, sont dans `jeu/animaux/`, et l'inspecteur règle leurs distances de fuite, leurs vitesses et le chemin de Tux.
- **Forêt plus grande** : des sentiers partent de la clairière vers quatre lieux : un ruisseau qu'on traverse sur un pont de bois (au nord), une cabane de bûcheron (à l'ouest), des aiguilles de schiste ardennaises (à l'est) et un hameau d'ardoise avec sa chapelle et son puits, au bout du chemin (au sud). Chaque lieu est une scène de `godot/lieux/`, chargée quand Woinux approche et retirée quand il s'éloigne, par un nœud `Lieu` de `Lieux` dont l'inspecteur règle les distances. `outils/generer_lieux.gd` les crée et dégage les arbres qui gênaient.
- **Végétation vivante** : l'herbe se couche sous les pas de Woinux et les fleurs s'écartent sur son passage (paramètre global `joueur`, que `main.gd` tient à jour ; le rayon et l'écart se règlent dans `decor/materiaux/herbe.tres` et `fleurs.tres`), et des feuilles tombent des feuillus en tournoyant : un nœud de particules par arbre dans `jeu/feuilles.tscn`, copie du modèle `jeu/objets/feuilles.tscn` (nombre, chute, couleurs), créés par `outils/placer_feuilles.gd`.
- **Traces** : Woinux laisse des empreintes de sabots fendus dans la boue du chemin, au bord de la mare et du ruisseau, partout dans la neige et sur le sol détrempé après la pluie ; elles s'effacent peu à peu (deux fois plus vite sous la pluie). Le nœud `Traces` règle le pas, la durée, les couleurs et les zones boueuses ; chaque empreinte est un Decal, `jeu/objets/empreinte.tscn`.
- **Quand on le laisse** : au bout de quelques secondes sans commande, Woinux se gratte le ventre, s'ébroue ou bâille ; au bout d'une cinquantaine de secondes, il s'assoit et s'endort, jusqu'à ce qu'une touche le réveille. Les quatre animations (Gratter, Ebrouer, Bailler, Dormir) sont faites dans Blender par `scripts/godot.py` ; les délais et la liste des gestes se règlent dans le groupe « Inactivité » de la scène principale.
- **Regard vivant** : Woinux tourne la tête vers ce qui est près de lui (glands, animaux, lucioles, endroits où agir), ou vers la caméra quand il ne fait rien, et cligne des yeux de lui-même. C'est le nœud `Regard` (un `SkeletonModifier3D`, sous le squelette de Woinux) : portée, angles maximaux, souplesse et fréquence des clignements se règlent dans l'inspecteur ; un nœud attire son regard s'il est dans le groupe `regardable`.
- **Mélange des animations** : un `AnimationTree` (nœud `Melange`, arbre `jeu/melange.tres` créé par `outils/creer_melange.gd`) fond le repos dans la marche selon la vitesse, accélère la cadence des pas jusqu'à la course, fait saluer Woinux de l'aileron en marchant (touche 2, ou quand Tux le salue) et passe en fondu aux autres animations.
- **Garde-robe** : la touche G ouvre un menu, sur le côté pour laisser voir Woinux, où il met l'une des tenues déjà gagnées (les autres sont grisées) ou aucune, et un chapeau ou aucun. La mise en page est `interface/garde_robe.tscn`, le style commun des menus `interface/theme.tres` (créés par `outils/creer_interface.gd`) ; les listes viennent du nœud `Joueur/GardeRobe`.
- **Menu de départ** : au lancement, un menu propose de jouer, de regarder le Spectacle, de voir les commandes (lues dans les Contrôles, donc à jour si on les change) ou de quitter, pendant que Woinux enchaîne ses mouvements derrière ; Échap le rouvre en cours de jeu. Mise en page : `interface/menu.tscn` ; le nœud `Interface/Menu` règle s'il s'ouvre au lancement et la liste des commandes montrées.
- **Réglages** : depuis le menu, le volume, la qualité de l'image (basse, moyenne, haute : anticrénelage, résolution 3D, ombres, halo et densité de l'herbe), la sensibilité de la caméra et le plein écran ; ils sont gardés dans `user://reglages.cfg`. Le nœud `Reglages` donne les valeurs de départ et ce que change chaque niveau de qualité.
- **Photo** : F12 (ou Impr. écran) cache l'interface, enregistre l'image dans `user://photos/` (sous Linux, `~/.local/share/godot/app_userdata/Woinux/photos/`) et annonce le nom du fichier. Le nœud `Photo` règle le dossier, ce qu'il cache et le flash.
- **Sauvegarde** : la partie (position de Woinux, panier et objets ramassés, pièces et tenues gagnées, tenue et chapeau portés, heure, temps qu'il fait, lucioles attrapées) s'enregistre d'elle-même dans `user://partie.cfg` après chaque changement, régulièrement et en quittant, et reprend au lancement (le menu propose alors *Continuer*) ; *Nouvelle partie* l'efface et recommence, en gardant les records. Le nœud `Sauvegarde` règle le fichier et la fréquence.
- **Performances** : les arbres passent à une version simplifiée au-delà de 30 m et ne sont plus dessinés au-delà de 75 à 85 m, rochers et petits objets plus tôt (`visibility_range` dans `decor/objets/*.tscn`, posé par `outils/optimiser_decor.gd`, à relancer après `generer_decor.gd`) ; l'herbe et les fleurs s'estompent au-delà de 20 m (réglable dans leurs matériaux) ; Woinux a ses niveaux de détail depuis l'import. Le niveau de qualité Moyenne (sans halo, ombre en 2 cascades) est choisi d'office au premier lancement sur un processeur graphique intégré. Mesuré en 960×720 sur un Intel HD 630, éditeur Godot ouvert à côté : 33 à 39 images/s en Moyenne, 45 à 50 en Basse, 20 à 26 en Haute (contre 15 à 19 avant).
- **Éditeur de décor** : le greffon « Peintre de décor » ([`addons/peintre_decor/`](godot/addons/peintre_decor/), activé dans le projet) ajoute un panneau à droite de l'éditeur. Ouvrez `decor/clairiere.tscn`, cochez « Peindre », choisissez épicéas, feuillus, rochers, fleurs, herbe ou la gomme, réglez le rayon et le nombre d'éléments par touche, puis cliquez ou glissez sur le sol de la vue 3D ; Maj + clic efface. Les arbres et rochers posés sont des copies des scènes de `decor/objets/` (taille, orientation et nuance au hasard, version lointaine comprise), à retoucher ensuite comme les autres ; fleurs et herbe s'ajoutent aux MultiMesh. Chaque trait s'annule d'un Ctrl+Z.
- **Bruits de pas et allures** : chaque sabot qui se pose fait un bruit, dans l'herbe ou sur les planches du pont et de la cabane, plus fort quand Woinux va vite (nœud `Joueur/Pas`, script [`jeu/bruit_pas.gd`](godot/jeu/bruit_pas.gd) : sons par sol, hauteurs de contact, volumes ; il se tait pendant le Spectacle, qui a sa bande-son). Les sons sont `sons/pas_herbe.tres` et `sons/pas_bois.tres`, qui tirent au hasard parmi des variantes synthétisées par `scripts/bruits_pas.py`. A et W changent l'allure de marche (Tortue, Hérisson, Sanglier, Lièvre), annoncée à l'écran ; un petit curseur sur le bord droit de l'écran (nœud `Interface/Vitesse`, script [`jeu/curseur_vitesse.gd`](godot/jeu/curseur_vitesse.gd)) règle la vitesse librement entre l'allure la plus lente et la plus rapide, à la souris. La vitesse est gardée dans la sauvegarde ; les vitesses et leurs noms sont les réglages *allures* et *noms_allures* du nœud `Scene`, Maj fait toujours courir.
- **Patauger** : Woinux entre dans la mare et dans le ruisseau, où il avance moins vite ; chaque pas éclabousse, fait un bruit mouillé et des rides sur la mare. En ressortant, il s'ébroue dès qu'il s'arrête. L'eau est une zone `ZoneEau` (script [`jeu/zone_eau.gd`](godot/jeu/zone_eau.gd)) dont la forme se règle dans `decor/clairiere.tscn` et `lieux/ruisseau.tscn` ; le ralentissement, les sons et le geste sont sur le nœud `Joueur/Patauger`. Elle est trop peu profonde pour nager.
- **Bain de boue** : dans la bauge, à l'ouest de la clairière, E fait se rouler Woinux dans la boue (animation *Rouler*). Son pelage se couvre de taches qui montent depuis les pieds ; l'eau, la pluie et les ébrouements les enlèvent peu à peu. La bauge est `jeu/objets/bauge.tscn` (nœud `Bauges` de la scène principale, à copier ailleurs), la boue un matériau en surimpression (`jeu/materiaux/boue_pelage.tres`, couleurs et hauteur) réglé par le nœud `Joueur/Boue` (vitesses de salissure et de lavage, maillages épargnés).
- **Pousser et faire rouler** : les pommes de pin au pied des épicéas et les cailloux ronds de la clairière et du bord du ruisseau roulent quand Woinux les pousse, vite s'ils sont légers, lentement s'ils sont lourds ; on peut par exemple pousser les cailloux dans le ruisseau. Ce sont des corps rigides (`jeu/objets/pomme_de_pin.tscn`, `caillou_roulant.tscn` : masse, rebond, frottement), rangés dans `jeu/roulants.tscn` (placés par `outils/placer_roulants.gd`) ; la force de Woinux se règle sur le nœud `Joueur/Pousser`.
- **Glissades** : avec C, Woinux se jette à plat ventre comme un manchot et glisse en suivant la pente : très loin sur la neige, à peine sur l'herbe. On le dirige avec Q et D ; il se relève quand il s'arrête ou bute, ou avec C ou S. Élan, frottements, vitesse maximale et virage se règlent sur le nœud `Joueur/Glissade` ([`jeu/glissade.gd`](godot/jeu/glissade.gd)).
- **Compagnon** : quand Tux traverse la clairière, saluez-le (touche 2) : il devient le compagnon de Woinux et le suit. De temps en temps, près d'un chêne, il flaire une truffe et fait signe de l'aileron à l'endroit ; en y fouillant (F), Woinux la trouve à coup sûr. À la tombée du jour (19 h 30), Tux rentre au village. Distances, vitesses, intervalle du flair et heure du retour se règlent dans le groupe *Compagnon* du nœud `Animaux/Tux`.
- **Carnet de nature** : chaque photo (F12) ajoute au carnet les animaux, plantes et champignons visibles, assez près ; N ouvre le carnet, avec une courte fiche par espèce photographiée et des « ??? » pour les autres. Chaque espèce est une ressource de `jeu/carnet/` (nom, fiche, début du nom des nœuds qui la représentent), listée sur le nœud `Carnet` ; le carnet est gardé dans la sauvegarde.
- **Troc au village** : au village, près du puits, un étal (E : troquer) échange le contenu du panier contre un chapeau de paille (2 truffes, ensuite dans la garde-robe), une lanterne qui éclaire Woinux la nuit (6 châtaignes) et un nichoir accroché au chêne au nord de la mare, où s'installent deux rouges-gorges (8 glands). Chaque offre est une ressource de `jeu/troc/` (nom, description, prix, objet obtenu), listée sur le nœud `Etal` ; les objets obtenus sont gardés dans la sauvegarde. Le chapeau de paille est fait dans Godot, dans `personnage/woinux.tscn`.
- **Cache-cache** : au pied de l'arbre de l'écureuil, à l'ouest de la clairière, E lance une partie de cache-cache : trois écureuils se cachent derrière des arbres alentour, du côté opposé à Woinux, et passent la tête de temps en temps. Il faut s'approcher de chacun en moins de 90 s ; le meilleur temps est gardé. Nombre, durée, rayon et distance se règlent sur le nœud `CacheCache`.
- **Succès** : de petits défis (tout ramasser, courir sous la pluie, s'endormir à la belle étoile, glisser 10 m dans la neige, se faire accompagner par Tux, remplir le carnet…), annoncés quand ils sont relevés et listés par le bouton *Succès* du menu (Échap). Chaque succès est une ressource de `jeu/succes/` (nom, description), listée sur le nœud `Succes` ; sa condition est écrite dans [`jeu/succes.gd`](godot/jeu/succes.gd), d'après le nom du fichier. Ils sont gardés dans la sauvegarde.
- **Jardin** : avec T, Woinux gratte la terre et plante un gland du panier devant lui (pas sur le chemin, ni trop près d'un arbre) ; une pousse de chêne sort de terre et devient un grand chêne en une journée de jeu. L'arbre est le même modèle que les chênes du décor (`decor/objets/feuillu_1.tscn`) ; tailles, durée de pousse et écarts se règlent sur le nœud `Jardin`, et les plantations sont gardées dans la sauvegarde.
- **Saisons** : elles changent tous les deux jours de jeu, en commençant par l'été ; la saison s'affiche avec l'heure. À l'automne les chênes roussissent et les fleurs se font rares, l'hiver ils perdent leurs feuilles, l'herbe ternit et la neige tombe, et au printemps tout reverdit. Le nœud `Saisons` règle la durée, la saison de départ, les teintes de l'herbe et la part des fleurs ; les couleurs d'automne sont dans `decor/materiaux/feuillage_caduc.tres`.
- **Vie de la mare** : trois poissons nagent sous les nénuphars, filent au fond quand Woinux approche et sautent parfois gober un insecte ; deux libellules font du sur-place au-dessus de l'eau puis filent d'un coup ; les nénuphars tanguent doucement, et fort quand Woinux patauge à côté. Poissons et libellules sont des scènes de `jeu/animaux/`, placées sous le nœud `VieMare` ; ils entrent aussi au carnet de nature.
- **Grotte** : à l'est des rochers des Ardennes, une grotte de schiste s'ouvre vers eux. Dedans il fait noir, et seules les lucioles attrapées éclairent Woinux en tournant autour de lui (plus il en a, plus on y voit) ; au fond, des cristaux luisent près d'un vieux coffre à ouvrir avec E (une seule fois). La grotte est générée par [`outils/creer_grotte.gd`](godot/outils/creer_grotte.gd) dans `lieux/grotte.tscn`, chargée par le nœud `Lieux/Grotte` ; obscurité, lumière par luciole et contenu du coffre se règlent dans l'inspecteur.
- **Ciel animé** : par beau temps, l'ombre des nuages glisse sur la clairière avec le vent ; quand la pluie cesse en journée, un arc-en-ciel se lève dos au soleil pendant une minute et demie ; les nuits claires, des étoiles filantes traversent le ciel. Tout se règle sur le nœud `CielAnime` (vent, force des ombres par temps, durée et taille de l'arc, étoiles filantes par minute) ; l'ombre des nuages est dans [`shaders/nuages.gdshaderinc`](godot/shaders/nuages.gdshaderinc), partagée par le sol, l'herbe et le feuillage.
- **Pas selon le sol** : en plus de l'herbe, des planches et de l'eau, les sabots de Woinux sonnent sur la terre des chemins et des sentiers, crissent dans la neige, font floc dans les flaques, roulent sur les cailloux (rochers, place du village, grotte) et froissent les feuilles mortes sous les feuillus (à l'automne et l'hiver, et toujours tout près des troncs). Les sons sont créés par `scripts/bruits_pas.py` ; sons, zones de cailloux, largeur des chemins et rayons des feuilles se règlent sur `Joueur/Pas`, groupe *Sols*.
- **Voix de Woinux** : il grogne selon son humeur : content en trouvant une truffe, un petit grognement pour un gland ou une châtaigne, déçu quand il fouille pour rien, surpris quand un oiseau s'envole près de lui, et il ronfle en dormant. Il pousse aussi un petit cri joyeux quand il salue (touche 2) et renifle et grogne en fouillant la terre. Les grognements sont synthétisés par `scripts/voix.py` (`sons/voix_*.tres`) ; le nœud `Joueur/Voix` associe un son à chaque humeur et règle la distance de surprise et le rythme des ronflements.
- **Expressions** : par-dessus les animations, Woinux hausse les sourcils de joie quand il est content, les lève très haut quand il est surpris, fronce les sourcils quand il boude après une fouille ratée, et a les paupières lourdes quand il est fatigué (tard le soir, ou après une longue course). Le nœud `Expressions`, sous le squelette après `Regard`, règle chaque expression (hausse et inclinaison des sourcils, fermeture des paupières) ; d'autres nœuds peuvent appeler `exprimer(nom, durée)`.
- **Bouche** : Woinux garde la bouche fermée au repos et l'ouvre quand il grogne (elle bat au rythme de la voix), quand il est content ou surpris, quand il bâille, rit ou danse ; il mâche quand il mange et la ferme pour dormir. Le nœud `Joueur/Bouche` (`jeu/bouche.gd`) règle l'ouverture au repos, l'ouverture pour chaque animation et chaque expression, la cadence de la voix et de la mastication ; d'autres nœuds peuvent appeler `ouvrir(valeur, durée)` ou `macher(durée)`. Il pilote la clé de forme `Fermee` des pièces de la bouche.
- **Pelage mouillé** : sous la pluie, ou en sortant de la mare ou du ruisseau, le pelage de Woinux devient plus sombre et brillant, puis sèche peu à peu, plus vite au soleil ; s'ébrouer en chasse une partie. Le nœud `Joueur/Pelage` travaille sur des copies des matériaux du pelage (les fichiers de `personnage/materiaux/` ne changent pas) et règle l'assombrissement, la brillance et les durées.
- **Couleurs du pelage** : dans la garde-robe (G), des pastilles changent la couleur du pelage (brun, roux, sanglier noir, gris cendré, blond), du groin (or, rose, brun, gris) et des défenses (ivoire, blanc, or) ; le choix est sauvegardé. Les palettes, et les matériaux teints par chacune, se règlent sur le nœud `Joueur/Pelage` ; le panneau de la garde-robe défile s'il ne tient pas à l'écran.
- **Réactions** : Woinux sursaute quand un oiseau s'envole tout près de lui ; quand il reste immobile, un papillon vient parfois se poser sur son groin et le fait rire ; sous la neige, il frissonne de temps en temps. Animations, distances, délais et point du groin se règlent sur le nœud `Joueur/Reactions`.
- **Boussole et carte** : une boussole en haut à gauche de l'écran donne les points cardinaux (le nord vers le ruisseau), la direction et la distance des lieux et de la pièce de tenue la plus proche (★). Tab ouvre la carte de la forêt, vue de dessus, qui se dévoile au fil des promenades : mare, ruisseau, chemins, arbres, lieux, et Woinux en flèche rouge ; ce qui a été vu est sauvegardé. Les nœuds `Interface/Boussole` et `Interface/Carte` règlent les noms des lieux, l'étendue de la carte, le rayon dévoilé et les couleurs.
- **Touches dans le jeu** : dans le menu (Échap), *Commandes* montre chaque touche sur un bouton : le presser puis appuyer sur une autre touche la change (Échap annule) ; une touche déjà prise est retirée à l'autre action, et l'aide en bas de l'écran suit. *Rétablir les touches* remet celles des Contrôles du projet, qui restent la base. Les touches changées sont gardées dans `user://reglages.cfg` (nœud `Reglages`).
- **Accessibilité** : dans *Réglages*, la taille du texte et des menus (normale, grande, très grande), des sous-titres pour les bruits importants (grognements de Woinux, oiseau qui s'envole, plouf dans l'eau, pluie qui commence), et des couleurs pour daltoniens pour les notes du Spectacle en rythme (palette d'Okabe et Ito ; chaque couloir a sa couleur en plus de sa flèche). Textes des sous-titres sur `Interface/SousTitres`, couleurs des couloirs sur `Interface/Rythme`.
- **Écran tactile** : sur une tablette (ou la version web sur tablette), un stick virtuel à gauche fait avancer et tourner Woinux, des boutons à droite le font sauter, agir, fouiller, courir et glisser, un bouton ouvre le menu, et glisser le doigt sur la moitié droite de l'écran tourne la caméra. Les commandes ne s'affichent que si l'appareil a un écran tactile (réglage *affichage* du nœud `Interface/Tactile` : automatique, toujours, jamais) ; chaque bouton de `interface/tactile.tscn` est un `TouchScreenButton` qui déclenche une action des Contrôles.
- **Deux joueurs** : F2, ou *Deux joueurs* dans le menu, fait venir Tux à côté de Woinux et partage l'écran en deux : à gauche la caméra de Woinux, à droite celle de Tux, qui le suit de dos. Tux se mène au clavier avec I J K L et U pour sauter, ou à la manette (stick gauche, bouton A), et ramasse lui aussi pour le panier commun. Tux joueur est `jeu/joueur2.tscn` (vitesse, saut), l'écran partagé `interface/ecran_partage.tscn`, et le nœud `DeuxJoueurs` règle la caméra de Tux. Deux vues coûtent plus cher à dessiner qu'une sur un petit processeur graphique.
- **Mode photo** : O fige le jeu et ouvre un panneau. La caméra devient libre : Z Q S D pour avancer et se décaler, A et E pour descendre et monter, clic droit maintenu pour regarder. Woinux prend une pose (salut, saut, rire, danse, lecture, sieste, glissade), on choisit un filtre (sépia, noir et blanc, ancien, couleurs vives), le flou de profondeur (net sur Woinux) et les coins sombres, puis *Prendre la photo* l'enregistre sans le panneau mais avec le filtre. Poses et filtres sont réglables sur `Interface/ModePhoto` (`interface/mode_photo.tscn`), le filtre est `shaders/filtre_photo.gdshader` sur le calque `FiltrePhoto`.
- **Fantôme de la course** : à chaque record de la course aux fanions, le trajet de Woinux (position, orientation, animation, 10 fois par seconde) est gardé dans `user://fantome_course.cfg`. À la course suivante, un Woinux transparent et bleuté rejoue ce meilleur trajet en même temps, pour voir où on gagne ou perd du temps. Transparence, teinte et fréquence sont sur le nœud `Course/Fantome` (`jeu/fantome.gd`).
- **Tenues ajoutées par les joueurs** : chaque fichier `.glb`, `.gltf` ou `.tscn` déposé dans le dossier `tenues` des données du jeu (`~/.local/share/godot/app_userdata/Woinux/tenues` sous Linux ; le bouton *Mes tenues (dossier)* de la garde-robe l'ouvre et recharge les tenues) devient un chapeau ou une tenue de la garde-robe, toujours disponible. Un fichier `.cfg` du même nom règle le nom, le genre (`chapeau` ou `tenue`), l'os qui la porte (`tete`, `corps`, `aileron_D`…), la position, la rotation et l'échelle ; sans lui, c'est un chapeau posé sur la tête. L'exemple `exemples/tenues/` (un chapeau de sorcier) montre le format. Les scènes `.tscn` qui contiennent un script sont refusées. Lecture dans `jeu/tenues_joueurs.gd`, dossier réglable sur `Joueur/GardeRobe`.
- **Ambiance** : la forêt vit au son : des oiseaux chantent dans les arbres le jour (merle, mésange, pinson, coucou ; pas sous la pluie ni la neige), les grenouilles coassent à la mare du soir au matin, les grillons chantent les nuits d'été et d'automne, le ruisseau coule près du pont et le vent souffle, plus fort sous la pluie et la neige. Chaque son vient d'un point de la forêt et grandit quand Woinux s'en approche. Les sons sont synthétisés par `scripts/ambiance.py` ; les sources sont les nœuds de `jeu/ambiance.tscn` (script `jeu/source_ambiance.gd` : heures, saisons, temps, intervalle, volume), sur le bus audio *Ambiance*, dont le volume se règle dans *Réglages* (*Bruits de la forêt*).
- **Musique** : un thème calme accompagne la promenade (harpe en arpèges, flûte et basse douce, 46 s en boucle), composé et synthétisé par `scripts/musique.py` (`sons/musique_promenade.ogg`). Il se fond et se met en pause quand la musique du Spectacle commence, reprend ensuite là où il s'était arrêté, et se fait plus discret la nuit. Le nœud `Musique` (script `jeu/musique.gd`) règle le volume, la baisse de nuit et les fondus ; la promenade et le Spectacle passent par le bus *Musique*, dont le volume se règle dans *Réglages*.
- **Traduction** : le jeu existe en français et en anglais, au choix dans *Réglages > Langue* (*Automatique* suit la langue du système). Le français est la langue d'origine : ses textes servent de clés, et la traduction anglaise est le fichier gettext `godot/traductions/en.po` (Poedit ou un éditeur de texte), chargé par Godot (*Projet > Paramètres du projet > Localisation*). `python3 scripts/traductions.py` recueille les textes des scènes, des scripts et des ressources, met à jour `woinux.pot` et les `.po` en gardant les traductions faites ; `--verifier` liste ce qui reste à traduire. Pour une autre langue, copier `woinux.pot` en `<code>.po`, le traduire, l'ajouter dans la Localisation et dans le réglage *codes_langues* du nœud `Reglages`. Dans un script, un texte affiché passe par `tr()` ; une ligne terminée par `# traduire` voit toutes ses chaînes recueillies.
- **Pêche** : au bord de la mare (au sud) et du ruisseau (à l'ouest du pont), une canne attend sur sa fourche. E lance la ligne : Woinux s'assoit, le bouchon flotte, puis plonge quand ça mord ; il faut alors ferrer (E) pendant que le curseur qui va et vient passe dans la zone verte, ni trop tôt ni trop tard. Gardon, carpe et brochet à la mare, truite et chabot au ruisseau, plus ou moins courants et difficiles. Chaque prise est comptée dans la sauvegarde, et un nouveau poisson entre au carnet de nature. Les poissons sont des ressources de `jeu/peche/` (espèce, coins, fréquence, difficulté, taille), listées sur chaque coin de pêche (`jeu/objets/coin_peche.tscn`, nœuds `Peche/Mare` et `Peche/Ruisseau`) ; les durées et la jauge se règlent sur `Interface/Peche`.
- **Cuisine** : au sud-ouest de la mare, un feu de camp crépite, et éclaire la clairière la nuit. E ouvre la cuisine : glands grillés (course plus rapide), châtaignes rôties (sauts plus hauts), truffe sous la braise (Woinux voit dans le noir) et soupe de la forêt (les deux premiers à la fois), payés avec le panier. Les bonus durent de deux à cinq minutes et s'affichent sous la boussole avec le temps qui reste. Chaque recette est une ressource de `jeu/recettes/` (comme une offre du troc, avec ses bonus et leur durée), listée sur le nœud `FeuCamp` (`jeu/objets/feu_camp.tscn`) ; la force des bonus se règle sur le nœud `Bonus`, la lumière de la vue de nuit est `Joueur/VueNuit`. Le menu de la cuisine est celui du troc (`interface/cuisine.tscn`).
- **Construction** : B fait choisir un objet obtenu au troc : banc (où Woinux s'assoit avec E), cabanon de planches, lanterne sur poteau (allumée la nuit) ou nichoir sur poteau. Son aperçu transparent suit Woinux, posé au sol devant lui ; E le pose, B passe à l'objet suivant, F range l'objet posé le plus proche, Échap arrête. Banc et cabanon s'échangent au village ; lanterne et nichoir se posent une fois troqués. Chaque objet est une ressource de `jeu/constructions/` (nom, objet du troc nécessaire, scène, nombre d'exemplaires, distance), listée sur le nœud `Construction` ; les scènes sont dans `jeu/objets/`, et les objets posés sont gardés dans la sauvegarde.
- **Escalade** : des rochers de schiste en dalles et de grandes souches se dressent autour de la clairière. Au pied, E fait grimper Woinux : il se hisse en se penchant en arrière, puis s'avance sur le sommet, où une truffe ou des châtaignes attendent ; pour redescendre, il saute ou marche dans le vide. Rochers et souches sont des scènes de `jeu/objets/` (`rocher_schiste.tscn`, `grande_souche.tscn`) placées sous le nœud `Escalade` avec leur cachette ; chacune a sa prise (`jeu/grimpable.gd`, une zone d'interaction) et son repère `Sommet`, qu'on peut ajouter à n'importe quel autre obstacle. Durées et inclinaison se règlent sur `Joueur/Escalade`.
- **Endurance** : courir fatigue Woinux ; la jauge *Forces*, sous le curseur de vitesse, se vide en 25 s de course d'une traite. À bout de souffle, il ne peut plus que marcher jusqu'à avoir repris un tiers de ses forces. Il récupère en mangeant (V : un gland, une châtaigne ou une truffe du panier, qui rendent de plus en plus), avec les plats du feu de camp (la soupe de la forêt le rend même infatigable trois minutes), vite en dormant, et doucement au repos. Fatigué, il a les paupières lourdes. Pertes, récupérations, seuils et ce que rend chaque aliment se règlent sur `Joueur/Endurance` ; les forces sont gardées dans la sauvegarde.
- **Sommeil choisi** : le soir (de 19 h à 5 h), à la porte de la cabane, E fait coucher Woinux. La nuit passe en accéléré pendant qu'il rêve : sur un nuage, dans un ciel mauve étoilé, il danse le Spectacle entre des glands et des châtaignes qui flottent, et la caméra tourne autour de lui. Au matin (7 h), il ressort devant la porte, ses forces revenues, et s'ébroue. Heures, durée du rêve et geste du réveil se règlent sur le nœud `Sommeil` (repère `Reveil` pour la sortie) ; le rêve est `interface/reve.tscn`, un petit monde à part dans sa propre vue (`jeu/reve.gd` : animations, caméra, fondus).
- **Chasse au trésor** : près du panneau, une vieille bouteille (E : lire le parchemin) contient un bout de carte déchirée. Une énigme mène à chaque morceau suivant (la souche aux amanites, la bauge, la rive du pont, le puits du village) : il faut y fouiller (F). L'énigme en cours reste affichée à gauche de l'écran, et relire la bouteille la rappelle. La carte complète, une croix marque le trésor sur la carte de la forêt (Tab) ; y fouiller déterre un coffre plein de glands, de châtaignes et de truffes, et un succès de plus. Les morceaux sont des repères `MorceauCarte` (énigme, rayon) sous le nœud `ChasseTresor`, dans l'ordre, avec le repère `Tresor` ; la récompense se règle sur le nœud. D'autres nœuds peuvent dessiner une croix sur la carte (groupe `repere_carte`).
- **Course de luge** : à l'ouest de la clairière, une butte en herbe se couvre de neige l'hiver. On grimpe sur sa plateforme par l'arrière (E), puis, en haut, E lance Woinux sur une luge rouge : il file sur la pente et au-delà, se dirige avec Q et D et freine avec S. Cinq fanions font une course chronométrée, avec son record (affiché sous celui de la course) et son fantôme (`user://fantome_luge.cfg`) ; hors de l'hiver, la piste est fermée. La piste est `jeu/piste_luge.tscn` (butte, plateforme, prise d'escalade, fanions sous `Course`) ; la course est le script de la course aux fanions (`jeu/course.gd`, qui a maintenant un nom, une clé de record et une saison) ; la luge est `Joueur/Luge` (`jeu/luge.gd`, une glissade assise : élan, frottements, vitesse maximale, virage) et son modèle `Joueur/Traineau`.
- **Concours de danse à deux** : en mode deux joueurs (F2), R lance un concours sur le Spectacle en rythme. Chacun a ses couloirs dans sa moitié d'écran : Woinux avec les flèches, Tux avec I J K L (ou la manette) ; Tux se place à côté de Woinux, sa caméra le filme de face, et il sautille à chaque note réussie. À la fin, le meilleur score gagne. Les couloirs de Tux et sa place se règlent dans le groupe *Concours à deux* du nœud `Interface/Rythme`. Pendant la danse, l'aide du bas de l'écran se cache pour laisser voir les verdicts.
- **Tir aux pommes de pin** : à l'entrée du village, un stand en bois porte cinq cibles peintes. Au stand, E lance une partie : Woinux se place derrière la ligne de tir, vise en tournant (Q et D) et lance ses dix pommes de pin avec X (ou E). Les cibles sont de vrais objets physiques qui basculent ; une cible penchée ou tombée compte comme renversée. Quand toutes sont à terre, le nombre de lancers est comparé au record. Le stand est `jeu/objets/stand_tir.tscn` (script `jeu/tir.gd` : lancers, durée, vitesse et angle du lancer, masse des pommes, inclinaison qui renverse) et une cible `jeu/objets/cible_bois.tscn` ; on en ajoute en dupliquant un nœud sous `Cibles`.
- **Habitants du village** : trois villageois sangliers vivent au village, chacun avec ses horaires. Gaston, le boulanger, tient l'étal le matin et prend le frais près du puits l'après-midi. Mirabelle, la jardinière, arrose ses salades, tire de l'eau puis regarde la forêt au couchant. Barnabé, l'ancien, se repose sur la place et va voir le stand de tir le soir. Ils marchent d'un repère à l'autre et rentrent chez eux la nuit. E : ils parlent (répliques, ce qu'ils font) et font de petites demandes : quelques glands, châtaignes ou truffes contre une récompense ; une demande faite, la suivante vient. Chacun est une instance de `jeu/objets/habitant.tscn` sous `Habitants` (nom, métier, couleurs, chapeau, répliques) ; ses horaires (ressources `Horaire` : début, fin, repère sous `Habitants/Lieux`, activité, chez lui) et ses demandes (ressources `Demande`) sont dans `jeu/habitants/`. Leur avancement est sauvegardé.
- **Événements saisonniers** : chaque saison a sa fête. En automne, la fête des châtaignes s'installe à l'entrée du village, avec ses guirlandes de fanions, sa table de marrons, des châtaignes à ramasser et un brasero où Woinux goûte des marrons chauds (E : il reprend des forces, et reçoit des châtaignes une fois par jour). En hiver, c'est le marché de Noël : chalets enneigés, sapin décoré et un étal de chocolat chaud et de pain d'épices (des recettes à bonus) ; dans la clairière, trois tas de neige deviennent des bonshommes, une boule par E. Au printemps, huit œufs peints sont cachés dans la forêt : tous trouvés, ils rapportent des glands et des truffes. Chaque événement est un nœud sous `Evenements` (script `jeu/evenement.gd` : saison, titre, annonce) ; ses enfants ne se montrent qu'à sa saison et se posent sur le relief. Les décors sont `jeu/evenements/*.tscn`, et `jeu/objets/oeuf.tscn` et `bonhomme_neige.tscn`. Ce qui est fait est sauvegardé et revient à zéro chaque année. Un étal peut maintenant donner son titre au menu (`titre`).
- **Animaux apprivoisables** : Piquant, un hérisson, trottine dans l'herbe à l'est de la clairière et se met en boule si Woinux arrive en courant. Avec E, Woinux lui offre un gland ; il en accepte un par heure de jeu, et après cinq cadeaux il fait confiance à Woinux et le suit partout (il le rejoint s'il est loin). Ensuite, E lui dit d'attendre sur place ou de suivre à nouveau. Le hérisson est `jeu/animaux/herisson.tscn` (script `jeu/apprivoisable.gd` : nom, cadeau et nombre de cadeaux, intervalle, maison et rayon de promenade, vitesses, peur) sous `Apprivoisables`, avec son repère `MaisonPiquant`. Sa confiance est sauvegardée. Un autre animal s'ajoute en instanciant la scène, ou en donnant le script à un autre modèle.
- **Nouveaux lieux** : trois lieux de plus dans la forêt, sur la carte et la boussole. Au sud du ruisseau, à l'ouest, une **cascade** tombe d'une falaise de rochers moussus dans un bassin, dans la brume et le grondement de l'eau. Au nord-ouest, une **tourbière** : tourbe sombre, sphaignes rouges et vertes, flaques, bouleaux morts, brume légère, un caillebotis de planches pour la traverser, et deux espèces à photographier pour le carnet (la linaigrette et le droséra). Au nord-est, une **tour de guet** de 7 m : on monte par l'échelle (E), et en haut, E fait tourner la vue tout autour de la forêt et dévoile toute la carte. Ce sont `lieux/cascade.tscn`, `lieux/tourbiere.tscn` et `lieux/tour_guet.tscn` (script `jeu/tour_guet.gd` : durée du panorama, rayon dévoilé, plongée), chargés comme les autres lieux par les nœuds de `Lieux`. `jeu/au_sol.gd` pose ses enfants sur le relief, et la chute d'eau a son shader (`shaders/cascade.gdshader`).
- **Faune nocturne** : la nuit, la forêt change d'habitants. Trois chouettes hulotte, perchées sur des arbres morts, tournent la tête vers Woinux, clignent des yeux, hululent (un son synthétisé par `scripts/ambiance.py`) et s'envolent faire un tour si on les approche de trop près. Des chauves-souris volettent en zigzags au-dessus de la mare et de la pierre plate dès le crépuscule. Au printemps et en été, des nuées de lucioles flottent autour de la mare, du ruisseau, de la tourbière et de la clairière. Sur la **pierre plate** à l'ouest, E ouvre de nuit le **ciel étoilé** : on y relie les étoiles (souris, ou flèches et E) pour retrouver quatre constellations, le Grand Sanglier, le Manchot, la Châtaigne et la Chouette, chacune avec sa légende et une récompense ; les étoiles d'une même constellation ont sa teinte, et celles qu'on peut relier brillent. Tout est sous `FauneNocturne` : `jeu/objets/chicot.tscn` et `jeu/animaux/chouette.tscn` (horaires, cris), `jeu/chauves_souris.gd` (nombre, rayon, hauteurs), `jeu/nuee_lucioles.gd` (horaires, saisons), `jeu/objets/pierre_plate.tscn`, et le ciel `Interface/CielEtoile` (`jeu/ciel_etoile.gd`) avec ses constellations en ressources (`jeu/constellations/*.tres` : étoiles, liens, couleur, récompense). Les liens retrouvés sont sauvegardés.
- **Cinématique d'ouverture** : au début d'une nouvelle partie (Jouer sans sauvegarde), Woinux se réveille devant sa cabane, bâille et s'ébroue, puis la caméra s'élève et survole la forêt (la clairière, le ruisseau, les rochers et la grotte, le village) pendant que le titre apparaît, avant de revenir en douceur se placer derrière lui. Échap, Entrée ou E la passe. C'est `jeu/ouverture.tscn` (nœud `Ouverture`, script `jeu/ouverture.gd` : heure du réveil, repère, durée du raccord, `active` pour la couper) ; le trajet de la caméra, les gestes de Woinux (pistes de méthode `geste`) et les titres sont des pistes de l'animation `survol` de son `AnimationPlayer`, à retoucher dans l'éditeur. Tous les lieux sont chargés le temps du survol. Les tests coupent la cinématique.
- **Journal illustré** : chaque succès et chaque découverte (une espèce photographiée ou pêchée, une constellation retrouvée, un lieu visité pour la première fois) ajoute une page au journal de Woinux, avec une photo prise aussitôt de ce que voit la caméra, sans l'interface. H ouvre le livre : à gauche la photo en polaroïd, à droite le titre, le jour et l'heure, et un petit texte ; les flèches tournent les pages. Le nœud `Journal` (`jeu/journal.gd` : dossier des photos, distance de découverte des lieux, titres et textes des pages de lieux) écoute le signal `Partie.decouverte` (émis avec `Partie.decouvrir(id, titre, texte)`, une page par id) ; il photographie avec son `SubViewport` `Vue`, qui partage le monde du jeu, et range les photos dans `user://journal`. Le livre est `interface/journal.tscn` (`jeu/menu_journal.gd`). Les pages sont sauvegardées.
- **Cartes des logiciels libres** : huit cartes à collectionner présentent un logiciel libre (Firefox, LibreOffice, GIMP, Inkscape, Blender, VLC, Godot, Audacity) : ce qu'il sait faire, son année, et le logiciel propriétaire qu'il peut remplacer. On les gagne en ramassant les cartes cachées le long des sentiers (elles flottent en tournant sur elles-mêmes), à chaque succès, ou au troc du village (« Carte du libre », une carte qui manque, tirée au hasard). Chaque nouvelle carte s'affiche quelques secondes et ajoute une page au journal. Les cartes sont des ressources `jeu/cartes/*.tres` (`jeu/carte_info.gd` : titre, série, texte, logiciel remplacé, année, étoiles, force, couleur et symbole de l'illustration) ; le nœud `Cartes` (`jeu/collection.gd`) les rassemble ; l'illustration est dessinée par `jeu/carte_vue.gd` (pas de logos, souvent des marques déposées). Les cartes cachées sont des scènes `jeu/objets/carte_cachee.tscn` sous le nœud `CartesCachees`, et l'offre du troc est `jeu/troc/carte_hasard.tres` (`OffreCarte`).

**Tout se modifie dans l'éditeur Godot :**

- `main.tscn` : la scène principale. Le ciel, le brouillard et les lumières sont dans `WorldEnvironment` et les nœuds `Cle`, `Appoint` et `Contre` ; la caméra part de la place du nœud `Camera3D`. L'inspecteur du nœud `Scene` règle l'enchaînement (liste des animations, dans l'ordre), les animations des touches 1 à 4, celles de la marche et de l'arrêt, celle qui joue la bande-son, les vitesses de Woinux et la caméra.
- `personnage/woinux.tscn` : Woinux, en scène Godot native. Ses animations (`personnage/animations/`) s'ouvrent et se modifient dans le panneau *Animation* ; on peut aussi en ajouter. Ses matières (`personnage/materiaux/`) et ses pièces se modifient comme le reste.
- `decor/clairiere.tscn` : la clairière. Chaque arbre, rocher, champignon ou galet est un nœud à déplacer, dupliquer ou supprimer, et chacun se teinte avec le paramètre *nuance* (section *Instance Shader Parameters* de l'inspecteur). L'herbe et les fleurs sont des `MultiMeshInstance3D` : le menu *MultiMesh > Populate Surface* de l'éditeur les redistribue.
- `decor/objets/*.tscn` : un modèle par objet. Le modifier change toutes ses copies ; les textes du panneau sont dans `panneau.tscn`. Chaque objet qui arrête Woinux a sa forme de collision, visible et modifiable. La souche, les amanites, le panneau et la mare ont un nœud `Interaction` (script [`interaction.gd`](godot/interaction.gd)) : sa forme `Portee` dit d'où Woinux peut agir, et l'inspecteur règle l'animation jouée, le texte affiché, l'assise et les rides de l'eau. Pour rendre un autre objet interactif, il suffit de lui ajouter un tel nœud.
- `decor/materiaux/` et `shaders/` : matériaux et shaders (vent dans le feuillage et l'herbe, eau de la mare).
- `jeu/` : ce qui fait la partie. `jeu/partie.gd` garde l'état de la partie (chargement automatique `Partie`) ; `jeu/cueillette.tscn` place les objets à ramasser, chacun un nœud à déplacer ou dupliquer, et `jeu/objets/` contient leurs modèles (script [`ramassable.gd`](godot/jeu/ramassable.gd) : sorte, nombre, éclat). `outils/placer_cueillette.gd` les replace au pied des feuillus, en effaçant les retouches. `jeu/quetes.tscn` range les pièces de chaque tenue dans un nœud au nom de la tenue : en ajouter ou en déplacer change la quête (`outils/placer_quetes.gd` les replace). Le nœud `Joueur/GardeRobe` dit quels maillages forment chaque tenue ; les tenues, le casque gaulois et le bonnet de Noël viennent de Blender avec Woinux (nœuds `Tenue_*`, cachés).

Le décor a été créé par [`godot/outils/generer_decor.gd`](godot/outils/generer_decor.gd). Le relancer recrée tout le dossier `decor/` et **efface les modifications** faites dans l'éditeur ; il ouvre un instant une fenêtre, sans laquelle Godot enregistrerait l'herbe vide :

```sh
godot --path godot -s outils/generer_decor.gd
```

Woinux vient de Blender : `scripts/godot.py` exporte [`godot/woinux.glb`](godot/woinux.glb) (squelette, paupières, les animations et les tenues), puis [`godot/outils/importer_woinux.gd`](godot/outils/importer_woinux.gd) le convertit en `personnage/`. Une seule commande fait les deux, sans perdre les retouches faites dans l'éditeur :

```sh
BLENDER=/chemin/vers/blender GODOT=/chemin/vers/godot scripts/vers_godot.sh            # garde les retouches
BLENDER=/chemin/vers/blender GODOT=/chemin/vers/godot scripts/vers_godot.sh --forcer   # refait tout depuis Blender
```

`personnage/woinux_genere.tscn` est refaite à chaque fois ; le jeu utilise `personnage/woinux.tscn`, une scène qui en hérite : c'est elle qu'on retouche (nœuds ajoutés, propriétés changées), et elle n'est jamais refaite. Une animation, une matière ou un maillage modifié dans l'éditeur depuis la dernière conversion est gardé tel quel (la commande dit lesquels ; empreintes dans `personnage/generation.cfg`), et les animations ajoutées à la bibliothèque y restent. Fermez l'éditeur Godot pendant la conversion, ou rechargez le projet ensuite.

L'enchaînement et les commandes sont dans [`godot/main.gd`](godot/main.gd). Sur un processeur graphique intégré (Intel HD 630), la scène tourne à environ 30 images/s en 960 × 720.

#### Exporter le jeu

Trois scripts exportent le jeu, avec les préréglages « Linux », « Windows » et « Web » de [`godot/export_presets.cfg`](godot/export_presets.cfg), qu'on retrouve dans l'éditeur (*Projet > Exporter*). Il faut les modèles d'export de la même version de Godot (*Éditeur > Gérer les modèles d'export*). Les fichiers vont dans `export/`, ignoré par git, et le journal de chaque export dans `export.log`.

```sh
GODOT=/chemin/vers/godot scripts/exporter_linux.sh            # export/linux/woinux.x86_64, un seul exécutable
GODOT=/chemin/vers/godot scripts/exporter_windows.sh          # export/windows/woinux.exe, un seul exécutable
GODOT=/chemin/vers/godot scripts/exporter_web.sh --servir     # export/web/index.html, puis http://localhost:8060/
```

Les scripts acceptent un autre dossier de sortie, et `--debug` pour une version de débogage. La version web n'utilise pas de fils d'exécution : elle tourne sur n'importe quel hébergement statique, sans en-têtes particuliers. Elle s'affiche avec le rendu Compatibilité (WebGL 2), un peu moins riche que celui du bureau. En WebGL, les nuances propres à chaque objet du décor sont limitées à 4096 : au-delà, certains objets gardent leur teinte de base. La page doit être servie par un serveur web : ouvrir `index.html` directement depuis le disque ne marche pas.

Le workflow GitHub [`.github/workflows/export.yml`](.github/workflows/export.yml) fait les trois exports à chaque étiquette `v*` (par exemple `git tag v1.0 && git push origin v1.0`) ou à la main (onglet *Actions*, *Export*, *Run workflow*). Il joint `woinux-linux.zip`, `woinux-windows.zip` et `woinux-web.zip` à une [version GitHub](https://github.com/HackTechDev/woinux3d/releases), publie la version web sur [GitHub Pages](https://hacktechdev.github.io/woinux3d/) et, si on lui en donne l'accès, l'envoie sur itch.io. Pour cela, une fois pour toutes, dans les réglages du dépôt sur GitHub :

- *Settings > Pages > Source* : **GitHub Actions** (pour la version web) ;
- pour itch.io : créer le projet sur itch.io, puis dans *Settings > Secrets and variables > Actions*, le secret `BUTLER_API_KEY` (clé d'API itch.io, *Settings > API keys* sur itch.io) et la variable `ITCH_PROJECT` (`utilisateur/woinux`). Les canaux envoyés sont `linux`, `windows` et `html5`.

#### Tests automatiques

Des tests lancent le jeu sans fenêtre et vérifient le déplacement (avancer, reculer, tourner, sauter, rester sur le sol), les collisions (un mur arrête Woinux, il ne passe pas sous le sol), l'enchaînement des animations, la sauvegarde et le chargement de toutes les scènes. Ils sont dans [`godot/tests/`](godot/tests/) (un fichier `test_*.gd` par test, sur la base `tests/base.gd`) et écrivent leurs sauvegardes dans un dossier temporaire, jamais dans celles du joueur. GitHub Actions les lance à chaque envoi ([`.github/workflows/tests.yml`](.github/workflows/tests.yml)).

```sh
GODOT=/chemin/vers/godot scripts/tester.sh                    # tous les tests
GODOT=/chemin/vers/godot scripts/tester.sh test_collision     # un seul
```

### Poses et accessoires

Dans `woinux2_poses.blend`, les images 1, 2 et 3 de la frise correspondent aux trois poses, et chaque accessoire a sa collection.

### Tenues

Dans chaque tenue, Woinux saute en faisant un tour sur lui-même pour montrer le logo du dos, bombe le torse, puis fait un clin d'œil pendant qu'une bulle affiche une phrase culte. L'animation boucle sur 4 secondes ; la tenue et la bulle ont chacune leur collection, faciles à masquer.

Les tenues partagent le t-shirt, la bulle et l'animation de [`scripts/tenue.py`](scripts/tenue.py) ; chacune a son script, qui fixe les couleurs, l'emblème, le couvre-chef et le texte de la bulle. Pour une nouvelle tenue, copiez `scripts/tenue_arch.py` et changez ces quatre éléments. Les logos sont des marques de leurs propriétaires, et ce projet n'est affilié à aucun d'eux ni approuvé par eux.

`woinux2_arch.blend` habille Woinux d'un t-shirt bleu et d'une casquette au logo d'Arch Linux ; la bulle dit « I use Arch, btw ». Le [logo](https://commons.wikimedia.org/wiki/File:Archlinux-logo-standard-version.svg) (`logos/archlinux.svg`), de Judd Vinet, Aaron Griffin et Levente Polyák, est dans le domaine public, mais Arch Linux reste une marque protégée. 

`woinux2_freebsd.blend` porte un t-shirt rouge à l'orbe cornu et des cornes rouges sur la tête ; la bulle dit « The Power to Serve », l'ancien slogan de FreeBSD. L'emblème est redessiné dans le script d'après le logo de FreeBSD, marque de la FreeBSD Foundation ; aucun fichier du logo n'est copié.

`woinux2_nethack.blend`, pour le jeu NetHack, porte une tunique couleur parchemin et un casque de fer nain ; la bulle reprend le message d'accueil du jeu, « Welcome to NetHack! ». Le logo (`logos/nethack.png`), du NetHack DevTeam, est une marque déposée ; il n'est pas couvert par la licence CC BY-SA du projet.

### Version à poils

`woinux2_poils.blend` ajoute un pelage court et une crête de soies de sanglier, soit environ 38 000 poils. Cette version n'est ni animée ni imprimable.

## Impression 3D

<img src="images/woinux_impression.png" width="380" alt="Version à imprimer de Woinux, en gris uni">

Le fichier STL contient un seul volume étanche, à plat en dessous.

- **Dimensions :** 111,7 × 72,3 × 100 mm (largeur × profondeur × hauteur)
- **Supports :** nécessaires sous les ailerons, le groin, les défenses, les yeux et la queue, et dans le haut de la bouche
- **Remplissage conseillé :** 10 à 15 %
- **Couleurs :** absentes du STL ; à peindre, ou à attribuer dans le slicer

### En couleurs

`woinux2_multicolore.3mf` contient onze pièces déjà assemblées et emboîtées sans chevauchement, pour les imprimantes multicolores. Si le slicer propose de les traiter comme un seul objet à plusieurs parties, acceptez, puis attribuez un filament à chacune : brun, beige, blanc (yeux, reflets et dents), noir, rouge sombre (intérieur de la bouche), rose (langue), brun rosé (lèvres), doré et brun foncé. La bouche reste ouverte dans les versions à imprimer.

### Variantes

<img src="images/woinux_variantes.png" width="560" alt="Porte-clés, tirelire vue de dos et son bouchon">

| Fichier | Contenu |
|---|---|
| [`woinux_porte_cles.stl`](variantes/woinux_porte_cles.stl) | Porte-clés de 50 mm (58 mm avec l'anneau), aux pointes renforcées |
| [`woinux_creux.stl`](variantes/woinux_creux.stl) | Version creuse pour la résine : corps à paroi de 2,5 mm et deux trous d'évacuation de 3,4 mm dessous, 73 cm³ au lieu de 263 |
| [`woinux_tirelire.stl`](variantes/woinux_tirelire.stl) | Tirelire de 100 mm, avec une fente de 31 × 3,8 mm sur la tête (la pièce de 2 € passe) |
| [`woinux_tirelire_bouchon.stl`](variantes/woinux_tirelire_bouchon.stl) | Bouchon conique pour l'ouverture du dos, avec 0,2 mm de jeu |

Ces réglages sont indicatifs : rien n'a encore été imprimé.

## Régénérer les fichiers

Les modèles sont construits par des scripts Python à partir de cotes relevées sur le dessin et définies dans [`scripts/woinux.py`](scripts/woinux.py) ; seules les arcades sont lues directement dans `woinux2.svg`. Avec Blender 5.2 :

```sh
blender -b --factory-startup --python-exit-code 1 --python scripts/modele.py         # woinux2.blend
blender -b --factory-startup --python-exit-code 1 --python scripts/anime.py          # woinux2_anime.blend
blender -b --factory-startup --python-exit-code 1 --python scripts/spectacle.py      # woinux2_spectacle.blend
blender -b --factory-startup --python-exit-code 1 --python scripts/tenue_arch.py     # woinux2_arch.blend
blender -b --factory-startup --python-exit-code 1 --python scripts/tenue_freebsd.py  # woinux2_freebsd.blend
blender -b --factory-startup --python-exit-code 1 --python scripts/tenue_nethack.py  # woinux2_nethack.blend
blender -b --factory-startup --python-exit-code 1 --python scripts/poses.py          # woinux2_poses.blend
blender -b --factory-startup --python-exit-code 1 --python scripts/poils.py          # woinux2_poils.blend
scripts/vers_godot.sh                                                                 # godot/woinux.glb puis godot/personnage/ (section Godot)
blender -b --factory-startup --python-exit-code 1 --python scripts/impression.py     # version à imprimer (.blend et .stl)
blender -b --factory-startup --python-exit-code 1 --python scripts/multicolore.py    # version multicolore (.3mf)
blender -b --factory-startup --python-exit-code 1 --python scripts/variantes.py      # variantes/*.stl
blender -b woinux2.blend --python-exit-code 1 --python scripts/images.py             # images du README
blender -b woinux2_poses.blend --python-exit-code 1 --python scripts/rendre.py -- 640 1:pose_gaulois 2:pose_noel 3:pose_portable
blender -b woinux2_poils.blend --python-exit-code 1 --python scripts/rendre.py -- 600 1:poils_face 2:poils_dos

# bande-son (à refaire avant spectacle.py si la chorégraphie change)
blender -b --factory-startup --python-exit-code 1 --python scripts/son.py -- /tmp/son.wav
ffmpeg -i /tmp/son.wav -c:a libvorbis -q:a 6 sons/woinux_spectacle.ogg

# vidéo du spectacle (480 images)
blender -b woinux2_spectacle.blend --python-exit-code 1 --python scripts/video.py -- /tmp/spectacle
ffmpeg -framerate 24 -i /tmp/spectacle/%04d.png -i /tmp/son.wav -c:v libx264 -crf 18 -pix_fmt yuv420p -c:a aac -b:a 192k -movflags +faststart videos/woinux_spectacle.mp4
ffmpeg -i videos/woinux_spectacle.mp4 -vf "fps=8,scale=260:-1,split[a][b];[a]palettegen=max_colors=96[p];[b][p]paletteuse=dither=bayer:bayer_scale=4" -loop 0 images/woinux_spectacle.gif

# GIF d'une tenue (rend une image sur deux) ; remplacer arch par freebsd ou nethack
blender -b woinux2_arch.blend --python-exit-code 1 --python scripts/video.py -- /tmp/arch
ffmpeg -framerate 12 -pattern_type glob -i '/tmp/arch/*.png' -vf "split[a][b];[a]palettegen=stats_mode=full[p];[b][p]paletteuse=dither=bayer:bayer_scale=4" -loop 0 images/woinux_arch.gif

# GIF de la rotation
mkdir -p /tmp/rotation && blender -b woinux2.blend --python-exit-code 1 --python scripts/gif.py -- /tmp/rotation
ffmpeg -framerate 12 -i /tmp/rotation/%03d.png -vf "split[a][b];[a]palettegen[p];[b][p]paletteuse" -loop 0 images/woinux_rotation.gif
```

Ces commandes remplacent les fichiers existants, y compris les retouches faites à la main dans Blender. Pour essayer sans rien écraser, ajoutez `-- dossier` à la fin des commandes de génération (toutes sauf celles des images).

## Licence

Woinux, par [HackTechDev](https://github.com/HackTechDev), est distribué sous licence [Creative Commons Attribution - Partage dans les mêmes conditions 4.0 International (CC BY-SA 4.0)](https://creativecommons.org/licenses/by-sa/4.0/deed.fr). Vous pouvez le partager et l'adapter, y compris à des fins commerciales, à condition de citer l'auteur et de conserver la même licence. Le texte complet se trouve dans [`LICENSE`](LICENSE). Les logos du dossier `logos/` et les emblèmes des tenues restent soumis aux droits et aux marques de leurs propriétaires.
