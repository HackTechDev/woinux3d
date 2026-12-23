# Idées d'amélioration du jeu Godot

Pistes pour faire de la clairière de Woinux (`godot/`) un vrai petit jeu. Chaque idée est indépendante ; les plus simples sont en tête de chaque partie.

Les idées déjà faites sont dans [`FEATURES_GAME.md`](FEATURES_GAME.md).

# Premières idées

## Jouabilité

- [ ] **4. Manette** : ajouter aux actions des Contrôles le stick gauche pour marcher, le stick droit pour la caméra et les boutons pour les mouvements. (Pour l'instant, seul le deuxième joueur a la manette : stick gauche et saut.)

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
- [ ] **134. QR code de l'association** : un QR code vers le site de l'association, généré à partir d'`association.cfg`, sur la page de l'association et sur le diplôme.
- [ ] **135. Compteur de stand** : un compte local et anonyme (parties lancées, questions réussies, diplômes remis), sans donnée personnelle, pour le bilan de l'événement.
- [ ] **136. Vérifier les contenus des membres** : un outil qui relit les fichiers de `contenus/` avant de les ajouter (champs manquants, série inconnue, texte trop long, carte en double) et explique chaque erreur.

## Accessibilité et diffusion

- [ ] **137. Lecture à voix haute** : les cartes, panneaux et questions lus par la synthèse vocale du système, et une police plus lisible au choix, pour les jeunes lecteurs et les personnes dyslexiques.
- [ ] **138. Deux niveaux de texte** : pour chaque carte, un texte simple pour les plus jeunes et un texte détaillé pour les curieux, au choix dans les réglages.
- [ ] **139. Traduire ensemble** : un modèle de fichier de traduction et un mode d'emploi pour que les membres traduisent le jeu dans d'autres langues, comme on le fait dans les projets libres.
- [ ] **140. Sur un Raspberry Pi** : un export pour processeur ARM avec des réglages allégés, pour faire tourner le jeu sur un petit ordinateur libre au stand.
- [ ] **141. Jouer hors ligne sur le web** : la version web installable et utilisable sans connexion une fois chargée, pratique dans les salles sans réseau.
