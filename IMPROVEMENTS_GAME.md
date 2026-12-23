# Idées d'amélioration du jeu Godot

Pistes pour faire de la clairière de Woinux (`godot/`) un vrai petit jeu. Chaque idée est indépendante ; les plus simples sont en tête de chaque partie.

## Jouabilité

- [x] **1. Courir** : une touche (Maj) pour courir, avec l'animation de marche jouée plus vite et une petite inclinaison du corps vers l'avant.
- [x] **2. Sauter** : une touche (Espace, la pause passant sur P) qui reprend le saut du Spectacle, avec la gravité du `CharacterBody3D` pour franchir le tronc couché.
- [x] **3. Interagir** : une touche (E) près d'un objet le fait réagir : Woinux renifle les amanites, s'assoit sur la souche, lit le panneau, fait des ronds dans l'eau de la mare.
- [ ] **4. Manette** : ajouter aux actions des Contrôles le stick gauche pour marcher, le stick droit pour la caméra et les boutons pour les mouvements. (Pour l'instant, seul le deuxième joueur a la manette : stick gauche et saut.)
- [x] **5. Caméra à la souris** : clic droit maintenu pour tourner autour de Woinux, molette pour zoomer ; la caméra s'approche quand un arbre la masque.
- [x] **6. Pas sur le relief** : incliner Woinux selon la pente et adapter la vitesse en montée et en descente.

## Objectifs

- [x] **7. Cueillette** : ramasser des glands, des châtaignes et des truffes cachés dans l'herbe et au pied des arbres, avec un compteur à l'écran ; un sanglier aime fouiller le sol.
- [x] **8. Fouiller** : une touche pour fouiller la terre avec le groin ; une truffe apparaît parfois, plus souvent sous les chênes.
- [x] **9. Quêtes des tenues** : les trois directions du panneau mènent chacune à un coin de la forêt où trouver un morceau de la tenue Arch Linux, FreeBSD ou NetHack ; une fois complète, Woinux la porte dans le jeu.
- [x] **10. Chasse aux lucioles** : attraper un nombre de lucioles avant la nuit.
- [x] **11. Course contre la montre** : un parcours de fanions dans la forêt, avec le meilleur temps enregistré.
- [x] **12. Petit Spectacle interactif** : rejouer la danse du Spectacle en appuyant en rythme sur les touches indiquées, avec un score.

## Monde

- [x] **13. Cycle jour et nuit** : le soleil tourne, le ciel rougit au couchant, les lucioles s'allument la nuit et une lune éclaire la clairière.
- [x] **14. Météo** : pluie avec flaques et ronds sur la mare, brume du matin, neige l'hiver (Woinux en bonnet de Noël, déjà modélisé dans Blender).
- [x] **15. Animaux** : papillons autour des fleurs, oiseaux qui s'envolent à l'approche, grenouille sur un nénuphar, écureuil dans un feuillu, et un Tux de passage.
- [x] **16. Forêt plus grande** : des sentiers vers d'autres lieux (ruisseau et pont, cabane, rochers des Ardennes, village), chargés au besoin.
- [x] **17. Végétation vivante** : l'herbe se couche sous les pas de Woinux, les fleurs s'écartent, les feuilles tombent des feuillus.
- [x] **18. Traces** : empreintes de sabots dans la boue du chemin et au bord de la mare, qui s'effacent peu à peu.

## Son

- [x] **19. Ambiance** : chants d'oiseaux, vent dans les arbres, coassements près de la mare, grillons la nuit, avec un son plus fort près de sa source (`AudioStreamPlayer3D`).
- [x] **20. Bruitages de Woinux** : pas sur l'herbe, la terre ou l'eau, grognements quand il fouille, petit cri quand il salue ; `scripts/son.py` sait déjà les synthétiser. *(Pas sur l'herbe et sur le bois : faits.)*
- [x] **21. Musique** : un thème calme pour la promenade, qui laisse place à la musique du Spectacle quand il commence.

## Personnage

- [x] **22. Nouvelles animations** : s'asseoir, se gratter, s'ébrouer, bâiller et s'endormir quand on ne le dirige plus pendant un moment.
- [x] **23. Regard vivant** : Woinux tourne la tête vers l'objet le plus proche ou vers la caméra, et cligne des yeux de lui-même, pas seulement pendant les animations.
- [x] **24. Mélange des animations** : un `AnimationTree` pour passer en douceur du repos à la marche et à la course selon la vitesse, et saluer en marchant.
- [x] **25. Garde-robe** : choisir dans un menu la tenue Arch Linux, FreeBSD ou NetHack, le casque gaulois ou le bonnet de Noël ; tous existent déjà dans les scripts Blender.

## Interface

- [x] **26. Menu de départ** : Jouer, Spectacle, Commandes (qui affiche les touches des Contrôles), Quitter.
- [x] **27. Réglages** : volume, qualité graphique (ombres, herbe, résolution), sensibilité de la caméra, enregistrés entre deux parties.
- [x] **28. Photo** : une touche qui masque l'interface et enregistre une capture dans un dossier d'images.
- [x] **29. Sauvegarde** : position de Woinux, objets ramassés, quêtes et tenue portée.
- [x] **30. Traduction** : textes de l'interface en français et en anglais, avec les outils de traduction de Godot.

## Technique

- [x] **31. Performances** : distance d'affichage par arbre (`visibility_range`), arbres lointains simplifiés et herbe qui s'estompe au loin, pour dépasser 60 images/s sur un processeur graphique intégré.
- [x] **32. Export** : versions Linux, Windows et web (HTML5) jouables, avec un lien dans le README et une publication sur itch.io.
- [x] **33. Tests automatiques** : les tests de déplacement, de collision et d'enchaînement lancés sans fenêtre à chaque commit (GitHub Actions).
- [x] **34. Chaîne Blender vers Godot** : une seule commande qui exporte Woinux de Blender, le convertit en scène Godot et garde les retouches faites dans l'éditeur, au lieu de les écraser.
- [x] **35. Éditeur de décor** : un petit outil dans l'éditeur Godot pour peindre arbres, rochers et fleurs directement sur le sol.

# Nouvelles idées

## Jouabilité

- [x] **36. Patauger et nager** : Woinux entre dans le ruisseau et la mare, avec éclaboussures, ronds dans l'eau et bruit de pas mouillés ; en ressortant, il s'ébroue tout seul.
- [x] **37. Bain de boue** : en vrai sanglier, il se roule dans la boue du chemin ; son pelage reste taché jusqu'à la prochaine pluie ou au prochain passage dans le ruisseau.
- [x] **38. Pousser et faire rouler** : pommes de pin, châtaignes et petits rochers qui roulent quand il les pousse (physique Godot), pour par exemple combler un gué.
- [x] **39. Glissades** : en hiver, glisser sur le ventre dans les pentes enneigées, comme un manchot, avec une vitesse qui dépend de la pente.
- [x] **40. Compagnon** : Tux suit Woinux s'il le salue, l'aide à chercher les truffes et rentre au village le soir.

## Objectifs

- [x] **41. Carnet de nature** : chaque animal, fleur ou champignon photographié s'ajoute à un album à compléter, avec une courte fiche.
- [x] **42. Troc au village** : échanger glands, châtaignes et truffes contre de nouveaux chapeaux, des graines à planter ou des objets de décor.
- [x] **43. Cache-cache** : les écureuils se cachent derrière les arbres ; il faut les retrouver avant la fin du temps.
- [x] **44. Succès** : une liste de petits défis (tout ramasser, courir sous la pluie, dormir à la belle étoile…) visible dans le menu.
- [x] **45. Jardin** : planter les glands ramassés ; un chêne pousse au fil des jours de jeu, peint avec le même outil que le décor.

## Monde

- [x] **46. Saisons** : printemps fleuri, été, automne aux feuilles rousses et hiver enneigé, qui se suivent au fil des jours de jeu ou selon la date réelle.
- [x] **47. Vie de la mare** : poissons qui fuient, nénuphars qui tanguent quand Woinux passe, libellules au-dessus de l'eau.
- [x] **48. Grotte** : sous les rochers des Ardennes, une grotte sombre à explorer, éclairée par les lucioles attrapées.
- [x] **49. Ciel animé** : arc-en-ciel après la pluie, étoiles filantes la nuit, nuages qui projettent leur ombre sur la clairière.

## Son

- [x] **50. Pas selon le sol, suite** : terre du sentier, feuilles mortes, neige, flaques et cailloux, en reprenant le nœud `Joueur/Pas`.
- [x] **51. Voix de Woinux** : petits grognements selon l'humeur (content en trouvant une truffe, surpris par un oiseau, ronflements en dormant).

## Personnage

- [x] **52. Expressions** : joie, surprise, fatigue ou bouderie par les sourcils, les paupières et les oreilles, mélangées aux animations.
- [x] **53. Pelage mouillé** : pelage plus sombre et brillant sous la pluie ou en sortant de l'eau, qui sèche peu à peu.
- [x] **54. Couleurs du pelage** : choisir dans la garde-robe une teinte de pelage, de groin ou de défenses.
- [x] **55. Réactions** : Woinux sursaute quand un oiseau s'envole, rit quand un papillon se pose sur son groin, frissonne sous la neige.

## Interface

- [x] **56. Boussole et carte** : une petite boussole en haut de l'écran vers les lieux et les quêtes, et une carte de la forêt qui se dévoile en marchant.
- [x] **57. Touches dans le jeu** : changer les touches depuis le menu Réglages, sans passer par l'éditeur, en gardant les Contrôles du projet comme base.
- [x] **58. Accessibilité** : taille du texte, sous-titres des bruits importants, couleurs adaptées aux daltoniens pour les notes du Spectacle.
- [x] **59. Écran tactile** : un stick virtuel et des boutons à l'écran, pour jouer sur tablette avec la version web.

## Technique

- [x] **60. Deux joueurs** : un deuxième Woinux (ou Tux) en écran partagé sur le même clavier ou à la manette.
- [x] **61. Mode photo avancé** : caméra libre, poses de Woinux, filtres et flou de profondeur avant la capture.
- [x] **62. Fantôme de la course** : rejouer le meilleur parcours de la course contre la montre sous la forme d'un Woinux transparent.
- [x] **63. Tenues ajoutées par les joueurs** : charger des tenues et chapeaux depuis un dossier `user://tenues`, en `.glb` ou en scène Godot.

# Encore d'autres idées

## Jouabilité

- [x] **64. Pêche** : une canne à la mare ou au ruisseau, un petit jeu de timing, et les poissons notés dans le carnet.
- [x] **65. Cuisine** : un feu de camp où préparer glands, châtaignes et truffes en recettes qui donnent un bonus (courir plus longtemps, voir dans le noir…).
- [x] **66. Construction** : poser des objets troqués (nichoir, lanterne, banc, cabane) n'importe où dans la clairière, gardés par la sauvegarde.
- [x] **67. Escalade** : grimper sur les rochers de schiste et les souches pour atteindre des cachettes en hauteur.
- [x] **68. Endurance** : la course fatigue Woinux ; il récupère en mangeant ou en dormant.
- [x] **69. Sommeil choisi** : dormir à la cabane fait passer la nuit en accéléré, avec un rêve en scène bonus.

## Mini-jeux

- [x] **70. Chasse aux trésors** : une carte déchirée en morceaux à réunir, une énigme par morceau.
- [x] **71. Course de luge** : en hiver, une pente enneigée avec chrono et fantôme.
- [x] **72. Concours de danse à deux** : le Spectacle en rythme en écran partagé, Woinux contre Tux.
- [x] **73. Tir aux pommes de pin** : renverser des cibles en bois au village.

## Monde

- [x] **74. Habitants du village** : des personnages avec leurs horaires, des dialogues et de petites demandes.
- [x] **75. Événements saisonniers** : fête des châtaignes en automne, marché de Noël et bonshommes de neige en hiver, chasse aux œufs au printemps.
- [x] **76. Animaux apprivoisables** : un écureuil ou un hérisson qui suit Woinux après plusieurs cadeaux.
- [x] **77. Nouveaux lieux** : une cascade, une tourbière, une tour de guet avec vue sur toute la forêt.
- [x] **78. Faune nocturne** : chouettes, chauves-souris, lucioles plus nombreuses, et des étoiles à relier en constellations.

## Présentation

- [x] **79. Cinématique d'ouverture** : Woinux se réveille dans sa cabane, et la caméra survole la forêt.
- [x] **80. Journal illustré** : chaque succès ou découverte ajoute une page avec une photo prise automatiquement.
- [x] **81. Météo en reflets** : des flaques qui reflètent le ciel et des gouttes sur l'objectif de la caméra.
- [x] **82. Musique dynamique** : des pistes qui changent selon le lieu, l'heure et la saison, avec des fondus.

## Technique

- [x] **83. Version web plus légère** : contourner la limite WebGL de 4096 réglages par objet (teintes du décor dans les couleurs des sommets).
- [x] **84. Sauvegardes multiples** : trois emplacements de partie, avec une miniature et la date.
- [x] **85. Mods** : en plus des tenues, ajouter des quêtes et des offres de troc depuis des fichiers `.tres` de `user://`.

# Nouvelles idées

## Vie de la forêt

- [x] **86. Écosystème** : les glands non ramassés deviennent de jeunes chênes ; les écureuils enterrent des réserves que Woinux peut déterrer en hiver.
- [x] **87. Traces d'animaux** : des empreintes de renard, de cerf ou de blaireau à suivre jusqu'à l'animal, pour le photographier pour le carnet.
- [x] **88. Orage** : du tonnerre, des éclairs qui illuminent la forêt, et Woinux qui s'abrite sous un arbre ou dans la cabane, l'air inquiet.
- [x] **89. Feuilles qui tombent** : en automne, des tas de feuilles où Woinux saute, et qui s'envolent quand il fonce dedans.

## Jeux et défis

- [x] **90. Courses contre Tux** : Tux défie Woinux sur le parcours de fanions ou sur la luge, avec un adversaire contrôlé par le jeu.
- [x] **91. Labyrinthe de haies** : un labyrinthe au village, avec un trésor au centre et un chrono.
- [x] **92. Cache-cache inversé** : Woinux se cache et un habitant le cherche ; il faut rester immobile dans les buissons.
- [x] **93. Défis du jour** : chaque jour de jeu, trois petites tâches (pêcher deux gardons, offrir une truffe à Mirabelle…) contre des récompenses.

## Woinux

- [x] **94. Humeur** : une jauge de bonne humeur (manger, danser, se rouler dans la boue, voir des amis) qui change ses expressions et ses animations.
- [x] **95. Nouveaux mouvements** : nager sous l'eau dans le bassin de la cascade, grimper aux échelles, se suspendre aux branches.
- [x] **96. Sac d'objets** : un inventaire pour emporter une lanterne la nuit, un parapluie sous la pluie ou une canne à pêche.

## Village et habitants

- [x] **97. Commandes du village** : l'étal reçoit des commandes (cinq poissons, dix châtaignes) qui rapportent des pièces pour des objets rares.
- [x] **98. Liens d'amitié** : chaque habitant a un niveau d'amitié qui débloque de nouveaux dialogues, des cadeaux et une petite histoire.
- [x] **99. Lettres** : une boîte aux lettres à la cabane, où les habitants laissent des invitations, des remerciements ou des indices.

## Présentation

- [x] **100. Album de fin de saison** : à chaque changement de saison, un petit diaporama des photos du journal sur la musique de promenade.
- [x] **101. Photo-finish** : aux arrivées de course ou de luge, un arrêt sur image façon photo de journal, à garder dans le journal.
- [x] **102. Menu vivant** : derrière le menu de départ, la forêt en direct à l'heure et à la saison de la partie, avec Woinux qui s'y promène.

# Linux et logiciels libres

Woinux est la mascotte d'une association qui fait la promotion de Linux et des logiciels libres : ces idées font du jeu un outil de découverte. Les illustrations sont originales, dans le style du jeu, plutôt que des copies des logos (souvent des marques déposées), et les textes restent vérifiables et relus par l'association.

## Cartes à collectionner

- [x] **103. Cartes des logiciels libres** : des cartes cachées dans la forêt, gagnées aux défis ou échangées au village. Chacune présente un logiciel (Firefox, LibreOffice, GIMP, Inkscape, Blender, VLC, Godot…) avec une illustration, ce qu'il sait faire et à quel logiciel propriétaire il peut se substituer.
- [x] **104. Cartes des distributions** : Debian, Ubuntu, Fedora, Arch, Linux Mint, openSUSE… avec une famille, un public (débutant, curieux, expert), une date et un trait marquant. Une série « famille » (Debian → Ubuntu → Mint) se complète en arbre généalogique.
- [x] **105. Cartes d'histoire** : les grandes dates (le projet GNU en 1983, la licence GPL en 1989, le premier message de Linus Torvalds en 1991, Tux dessiné par Larry Ewing en 1996, Wikipédia), rangées sur une frise dans le journal.
- [x] **106. Cartes des commandes** : `ls`, `cd`, `cp`, `grep`, `man`… avec un exemple, et un niveau d'étoiles selon la difficulté.
- [x] **107. Album de cartes** : un classeur dans le menu, par séries, avec les cartes manquantes en silhouette et une récompense par série complète (une tenue, un chapeau…).
- [x] **108. Bataille de cartes** : un petit jeu de cartes contre les habitants ou Tux ; chaque carte a des valeurs (âge, nombre de contributeurs, poids…) et on joue la meilleure, comme au jeu des 7 familles ou au Top Trumps.

## Apprendre en jouant

- [x] **109. Le terminal de la cabane** : un vieil ordinateur où taper de vraies commandes, avec un système de fichiers imaginaire (`ls` pour voir les objets cachés, `cat lettre.txt` pour lire un indice, `cd grotte`).
- [x] **110. Quête des quatre libertés** : quatre gardiens dans la forêt, chacun pour une liberté du logiciel libre (utiliser, étudier, partager, modifier), avec une petite énigme et une explication simple.
- [x] **111. Quiz du village** : un habitant pose des questions (vrai ou faux, QCM) sur Linux et le libre, avec une réponse expliquée et des glands à gagner. Les questions sont des ressources `.tres` que l'association peut enrichir.
- [x] **112. Le partage fait grandir** : partager (donner une recette, prêter un outil à un habitant) rapporte plus que garder, pour illustrer l'idée du logiciel libre sans discours.
- [x] **113. Atelier de réparation** : un objet cassé au village (une horloge, un moulin) dont on peut « ouvrir le code », c'est-à-dire voir l'intérieur et le réparer, alors qu'un autre objet scellé ne se répare pas : la différence entre code ouvert et fermé.

## Monde et personnages

- [x] **114. Le manchot libraire** : Tux tient une bibliothèque au village où l'on emprunte librement cartes et livres, face à un marchand qui vend des objets « sous licence » qu'on n'a pas le droit de prêter.
- [x] **115. Install party** : un événement au village où les habitants apportent leurs vieux ordinateurs ; Woinux les aide à installer Linux par un petit jeu de tri et de branchement, et les machines reprennent vie.
- [x] **116. Tenues de distributions** : en plus d'Arch, FreeBSD et NetHack, des tenues inspirées d'autres projets libres, gagnées en complétant les séries de cartes correspondantes.
- [x] **117. Panneaux d'information** : le long des sentiers, des panneaux qui expliquent une notion (open source, licence, communauté, format ouvert) en deux phrases, avec une carte à gagner en les lisant tous.

## Pour l'association

- [x] **118. Mode salon** : pour les stands et les événements, la partie repart du début après quelques minutes sans joueur, les menus de sortie sont masqués et une démo tourne en attente.
- [x] **119. Page de l'association** : un panneau dans le menu avec le nom, le site et les prochaines rencontres de l'association, réglables dans un fichier sans toucher au code.
- [x] **120. Contenus ajoutés par les membres** : cartes, questions du quiz et panneaux sont de simples fichiers `.tres` (ou texte) que les bénévoles écrivent eux-mêmes, avec un modèle documenté.
- [x] **121. Diplôme de fin** : quand toutes les séries sont complètes, un diplôme imprimable « Explorateur du libre » avec le nom du joueur, à distribuer sur les stands.

# Idées pour la suite

## Apprendre le terminal

- [ ] **122. Tubes et redirections** : de nouvelles missions au terminal de la cabane où l'on enchaîne des commandes avec `|` et `>` (trier la liste des glands, garder les plus gros dans un fichier), chaque étape montrée par un tuyau qui relie deux machines.
- [ ] **123. Le sentier des dossiers** : un coin de forêt bâti comme une arborescence (chaque clairière est un dossier, chaque panneau un chemin) où l'on apprend `cd`, `..`, les chemins relatifs et absolus en se déplaçant pour de vrai.
- [ ] **124. Les coffres à droits** : des coffres marqués `r`, `w` et `x` pour le propriétaire, le groupe et les autres ; on les ouvre, les remplit ou les verrouille avec `chmod` pour comprendre les permissions.

## Comprendre le libre

- [ ] **125. Formats ouverts** : une lettre ancienne enregistrée dans un format fermé que plus aucune machine ne lit, à côté d'une autre en format ouvert toujours lisible ; on trie des fichiers (ODT, PNG, Ogg, Markdown) selon qu'on peut les ouvrir dans vingt ans.
- [ ] **126. Contribuer à un projet** : un habitant signale un défaut dans le moulin ; Woinux propose une correction, un autre habitant la relit, puis on la fusionne : le cycle d'une contribution (signalement, correctif, relecture), expliqué sans jargon.
- [ ] **127. Licences à associer** : un petit jeu où l'on relie des licences (GPL, MIT, CC BY-SA, CC0) à ce qu'elles permettent et demandent (partager, modifier, citer l'auteur, garder la même licence).
- [ ] **128. Sécurité au quotidien** : un gardien apprend à fabriquer une phrase de passe solide, à faire ses mises à jour et à se méfier d'un faux message, avec des cartes à gagner.

## Cartes à collectionner

- [ ] **129. Série des formats et des communautés** : une cinquième série (formats ouverts, protocoles comme HTML et le courriel, communautés comme les groupes d'utilisateurs locaux), avec sa page dans l'album et sa récompense.
- [ ] **130. Échange de cartes à deux** : en mode deux joueurs, chacun propose une carte en double et on échange, pour montrer que partager ne fait rien perdre.
- [ ] **131. Planches imprimables** : exporter les cartes de l'album en planches à imprimer et découper, pour des ateliers sans écran.

## Pour l'association

- [ ] **132. Mode animateur** : un menu caché (raccourci réglable) pour donner des cartes, avancer l'heure, régler la difficulté ou relancer une démonstration pendant un atelier.
- [x] **133. Parcours de cinq minutes** : une version guidée et courte pour les stands (une carte, une question, un panneau), qui se termine par un petit diplôme.
- [ ] **134. QR code de l'association** : un QR code vers le site de l'association, généré à partir d'`association.cfg`, sur la page de l'association et sur le diplôme.
- [ ] **135. Compteur de stand** : un compte local et anonyme (parties lancées, questions réussies, diplômes remis), sans donnée personnelle, pour le bilan de l'événement.
- [ ] **136. Vérifier les contenus des membres** : un outil qui relit les fichiers de `contenus/` avant de les ajouter (champs manquants, série inconnue, texte trop long, carte en double) et explique chaque erreur.

## Accessibilité et diffusion

- [ ] **137. Lecture à voix haute** : les cartes, panneaux et questions lus par la synthèse vocale du système, et une police plus lisible au choix, pour les jeunes lecteurs et les personnes dyslexiques.
- [ ] **138. Deux niveaux de texte** : pour chaque carte, un texte simple pour les plus jeunes et un texte détaillé pour les curieux, au choix dans les réglages.
- [ ] **139. Traduire ensemble** : un modèle de fichier de traduction et un mode d'emploi pour que les membres traduisent le jeu dans d'autres langues, comme on le fait dans les projets libres.
- [ ] **140. Sur un Raspberry Pi** : un export pour processeur ARM avec des réglages allégés, pour faire tourner le jeu sur un petit ordinateur libre au stand.
- [ ] **141. Jouer hors ligne sur le web** : la version web installable et utilisable sans connexion une fois chargée, pratique dans les salles sans réseau.
