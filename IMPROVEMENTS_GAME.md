# Idées d'amélioration du jeu Godot

Pistes pour faire de la clairière de Woinux (`godot/`) un vrai petit jeu. Chaque idée est indépendante ; les plus simples sont en tête de chaque partie.

## Jouabilité

- [x] **1. Courir** : une touche (Maj) pour courir, avec l'animation de marche jouée plus vite et une petite inclinaison du corps vers l'avant.
- [ ] **2. Sauter** : une touche (Espace, la pause passant sur Échap ou P) qui reprend le saut du Spectacle, avec la gravité du `CharacterBody3D` pour franchir le tronc couché.
- [ ] **3. Interagir** : une touche (E) près d'un objet le fait réagir : Woinux renifle les amanites, s'assoit sur la souche, lit le panneau, fait des ronds dans l'eau de la mare.
- [ ] **4. Manette** : ajouter aux actions des Contrôles le stick gauche pour marcher, le stick droit pour la caméra et les boutons pour les mouvements.
- [ ] **5. Caméra à la souris** : clic droit maintenu pour tourner autour de Woinux, molette pour zoomer ; la caméra s'approche quand un arbre la masque.
- [ ] **6. Pas sur le relief** : incliner Woinux selon la pente et adapter la vitesse en montée et en descente.

## Objectifs

- [ ] **7. Cueillette** : ramasser des glands, des châtaignes et des truffes cachés dans l'herbe et au pied des arbres, avec un compteur à l'écran ; un sanglier aime fouiller le sol.
- [ ] **8. Fouir** : une touche pour fouiller la terre avec le groin ; une truffe apparaît parfois, plus souvent sous les chênes.
- [ ] **9. Quêtes des tenues** : les trois directions du panneau mènent chacune à un coin de la forêt où trouver un morceau de la tenue Arch Linux, FreeBSD ou NetHack ; une fois complète, Woinux la porte dans le jeu.
- [ ] **10. Chasse aux lucioles** : attraper un nombre de lucioles avant la nuit.
- [ ] **11. Course contre la montre** : un parcours de fanions dans la forêt, avec le meilleur temps enregistré.
- [ ] **12. Petit Spectacle interactif** : rejouer la danse du Spectacle en appuyant en rythme sur les touches indiquées, avec un score.

## Monde

- [ ] **13. Cycle jour et nuit** : le soleil tourne, le ciel rougit au couchant, les lucioles s'allument la nuit et une lune éclaire la clairière.
- [ ] **14. Météo** : pluie avec flaques et ronds sur la mare, brume du matin, neige l'hiver (Woinux en bonnet de Noël, déjà modélisé dans Blender).
- [ ] **15. Animaux** : papillons autour des fleurs, oiseaux qui s'envolent à l'approche, grenouille sur un nénuphar, écureuil dans un feuillu, et un Tux de passage.
- [ ] **16. Forêt plus grande** : des sentiers vers d'autres lieux (ruisseau et pont, cabane, rochers des Ardennes, village), chargés au besoin.
- [ ] **17. Végétation vivante** : l'herbe se couche sous les pas de Woinux, les fleurs s'écartent, les feuilles tombent des feuillus.
- [ ] **18. Traces** : empreintes de sabots dans la boue du chemin et au bord de la mare, qui s'effacent peu à peu.

## Son

- [ ] **19. Ambiance** : chants d'oiseaux, vent dans les arbres, coassements près de la mare, grillons la nuit, avec un son plus fort près de sa source (`AudioStreamPlayer3D`).
- [ ] **20. Bruitages de Woinux** : pas sur l'herbe, la terre ou l'eau, grognements quand il fouille, petit cri quand il salue ; `scripts/son.py` sait déjà les synthétiser.
- [ ] **21. Musique** : un thème calme pour la promenade, qui laisse place à la musique du Spectacle quand il commence.

## Personnage

- [ ] **22. Nouvelles animations** : s'asseoir, se gratter, s'ébrouer, bâiller et s'endormir quand on ne le dirige plus pendant un moment.
- [ ] **23. Regard vivant** : Woinux tourne la tête vers l'objet le plus proche ou vers la caméra, et cligne des yeux de lui-même, pas seulement pendant les animations.
- [ ] **24. Mélange des animations** : un `AnimationTree` pour passer en douceur du repos à la marche et à la course selon la vitesse, et saluer en marchant.
- [ ] **25. Garde-robe** : choisir dans un menu la tenue Arch Linux, FreeBSD ou NetHack, le casque gaulois ou le bonnet de Noël ; tous existent déjà dans les scripts Blender.

## Interface

- [ ] **26. Menu de départ** : Jouer, Spectacle, Commandes (qui affiche les touches des Contrôles), Quitter.
- [ ] **27. Réglages** : volume, qualité graphique (ombres, herbe, résolution), sensibilité de la caméra, enregistrés entre deux parties.
- [ ] **28. Photo** : une touche qui masque l'interface et enregistre une capture dans un dossier d'images.
- [ ] **29. Sauvegarde** : position de Woinux, objets ramassés, quêtes et tenue portée.
- [ ] **30. Traduction** : textes de l'interface en français et en anglais, avec les outils de traduction de Godot.

## Technique

- [ ] **31. Performances** : distance d'affichage par arbre (`visibility_range`), arbres lointains simplifiés et herbe qui s'estompe au loin, pour dépasser 60 images/s sur un processeur graphique intégré.
- [ ] **32. Export** : versions Linux, Windows et web (HTML5) jouables, avec un lien dans le README et une publication sur itch.io.
- [ ] **33. Tests automatiques** : les tests de déplacement, de collision et d'enchaînement lancés sans fenêtre à chaque commit (GitHub Actions).
- [ ] **34. Chaîne Blender vers Godot** : une seule commande qui exporte Woinux de Blender, le convertit en scène Godot et garde les retouches faites dans l'éditeur, au lieu de les écraser.
- [ ] **35. Éditeur de décor** : un petit outil dans l'éditeur Godot pour peindre arbres, rochers et fleurs directement sur le sol.
