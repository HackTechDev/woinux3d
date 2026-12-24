# Ajouter des contenus au jeu, sans programmer

Les bénévoles de l'association peuvent enrichir le jeu avec de simples fichiers texte : cartes à
collectionner, questions du quiz, panneaux d'information dans la forêt, quêtes des habitants,
offres de l'étal. Pas besoin d'écrire de code.

## Où déposer les fichiers

- **Pour qu'ils fassent partie du jeu** (et partent dans la version web et les exports) : dans
  `godot/contenus/`, puis refaire l'export.
- **Pour essayer sur un ordinateur, sans refaire le jeu** : dans le dossier `mods` des données du
  jeu (`user://mods`, c'est-à-dire `~/.local/share/godot/app_userdata/Woinux/mods` sous Linux).

Au lancement, une annonce dit ce qui a été ajouté. Un fichier mal écrit est simplement ignoré
(un message l'explique dans la console de Godot).

## Les modèles

Copiez un fichier de [`modeles/`](modeles), renommez-le (lettres minuscules, sans espace ni
accent : `carte_kdenlive.tres`), puis changez les textes entre guillemets. Les fichiers s'ouvrent
avec n'importe quel éditeur de texte (ou avec l'inspecteur de Godot).

| Modèle | Ajoute | Champs à remplir |
|---|---|---|
| `carte_kdenlive.tres` | une carte à collectionner | `titre`, `serie` (`logiciels`, `distributions`, `histoire` ou `commandes`), `texte`, `detail`, `annee`, `public`, `etoiles` (1 à 5), `force` (1 à 10, pour la bataille), `couleur`, `symbole` (2 lettres) |
| `question.tres` | une question au quiz de Barnabé | `texte`, `reponses` (entre guillemets, séparées par des virgules), `bonne` (0 pour la première réponse), `explication` |
| `questions.txt` | plusieurs questions d'un coup, en texte simple | `Q:` la question, `R:` les réponses (une `*` devant la bonne), `E:` l'explication, une ligne vide entre deux questions |
| `panneau.tres` | un panneau d'information dans la forêt | `titre` (écrit sur le panneau), `texte` (lu avec E), `position` (x, 0, z en mètres ; la clairière est autour de 0, 0, 0), `lacet` (orientation, en degrés) |
| `quete.tres` | une quête d'un habitant | `habitant` (Gaston, Mirabelle ou Barnabé), `texte`, `merci`, `objet` et `nombre` demandés, `recompense` et `recompense_nombre` |
| `offre.tres` | une offre de l'étal du troc | `nom`, `description`, `objet`, prix en `glands`, `chataignes`, `truffes`, `pieces` |

## Règles

- Le nom de fichier d'une carte est son identifiant : il ne doit pas être celui d'une carte du jeu
  (voir `godot/jeu/cartes/`). Une carte ajoutée compte dans sa série : la série et le diplôme
  demandent alors de la trouver aussi.
- Gardez des informations exactes et vérifiables, accessibles aux enfants, et des textes courts
  (deux ou trois phrases).
- N'utilisez pas de logos ni d'images de marques : les cartes du jeu sont dessinées avec une
  couleur et un symbole.
- Par sécurité, un fichier de `user://mods` qui contient autre chose que des données simples est
  refusé. Partez toujours d'un modèle, et ne changez pas la
  ligne `[ext_resource ...]` des modèles.
- Les textes ajoutés restent en français dans la version anglaise du jeu, sauf si on ajoute leur
  traduction dans `godot/traductions/en.po`.
