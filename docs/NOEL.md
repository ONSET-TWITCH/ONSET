# Effets de fêtes (Noël, puis Nouvel An)

Noël s'affiche du 1er au 31 décembre, le Nouvel An du 1er au 3 janvier 2027,
puis tout s'éteint seul le 4 janvier. L'app suit l'horloge du téléphone : chacun
change à son minuit, sans serveur et sans mise à jour.
Le réglage **Paramètres › Général › Effets de fêtes** les coupe, et rien ne
bouge si le téléphone réduit les animations.

## Noël

- **Lancement** : la boule à neige, un film de 2,5 s calculé en 3D (`assets/festive/globe_phone.mp4` et `globe_tablet.mp4`, choisi selon la forme de l'écran), à chaque démarrage à froid depuis l'icône. Il finit sur le même ciel et le même village que l'accueil, qui prend le relais sans coupure. « Joyeuses fêtes » est écrit par l'app, dans sa langue : le film ne contient aucun texte. Si le film n'est pas prêt en 1,2 s ou ne s'ouvre pas, l'animation habituelle joue. Tant que l'accueil de la première installation n'est pas terminé, l'animation habituelle reste (`lib/widgets/launch/festive_intro.dart`).
- **Décor derrière l'accueil** (`lib/widgets/festive/festive_scene.dart`) : aurore, étoiles, neige, village, passage du traîneau. Il est peint derrière les pages, jamais par-dessus le texte. En thème clair, seules la neige et le traîneau restent.
- **Neige posée sur les vignettes**, à balayer du doigt, et **guirlandes sur les vignettes LIVE** (`festive_thumb.dart`).
- **Tirer pour actualiser** secoue une boule à neige, et **le village s'allume en bas de Suivis** (`festive_list.dart`).

## Nouvel An (`lib/widgets/festive/new_year/`)

- **À minuit sur l'accueil** : une pastille « 2027 dans 5 », la neige écrit 3, 2, 1, puis les vignettes de l'accueil s'envolent et forment 2027 (`new_year_show.dart`, `new_year_play.dart`). Le spectacle dure 8 s et se passe d'un appui. Noël est remplacé dessous, sans redémarrage.
- **À minuit devant un live, une VOD, un retour en arrière ou une autre page** : la version courte, 4 s, un feu d'artifice par-dessus la vidéo qui ne bloque aucun appui (`new_year_moment.dart`). En paysage sur un téléphone, elle reste sur la vidéo (`NewYearVideo`).
- **Une seule fois pour chacun** : qui n'était pas sur l'accueil à minuit voit le grand spectacle à sa première arrivée sur l'accueil, jusqu'au 3 janvier. `newYearSeen` (réglages) retient qu'il a été vu. Une page ouverte ou l'app quittée avant que 2027 soit formé : il revient la fois suivante.
- **Lancement du 1er au 3 janvier** : la boule à neige éclate en feu d'artifice (`launch_phone.mp4`, `launch_tablet.mp4`).
- **Thème** : ville illuminée, ballons 2027, guirlandes dorées et étincelle sur les vignettes, chapeaux sur les avatars (`new_year_scene.dart`, `festive_thumb.dart`).

`NewYearClock` tient l'heure avec un seul minuteur, posé sur le prochain
instant utile. Les images du spectacle sont chargées juste avant et libérées
juste après. L'année est dans `Festive.newYear`.

Pour le revoir sur un appareil : régler la date au 31 décembre 2026, 23 h 58.
S'il a déjà été vu, effacer d'abord les données de l'app.

## Ce qui l'arrête

Tout bouge sur une seule horloge à 30 images par seconde
(`festive_world.dart`). Elle s'arrête dès qu'un live, une VOD, un clip, une
autre page, une fenêtre ou le mini-lecteur passe devant, sur les onglets En
direct et Clips, et quand l'app passe en arrière-plan. Sur un appareil trop
lent, le décor reste affiché mais ne bouge plus.

## L'animation d'origine est intacte

Le lancement habituel (`launch_intro.dart`, `_IntroFrame`) n'a pas changé :
`_playFilm` lance le film, `_playBase` lance l'animation habituelle. L'état
d'avant Noël est marqué par le tag git `onset-avant-noel`.

## Revenir à ONSET sans les fêtes

Rien à faire : hors saison, l'app est exactement l'ONSET habituel. Pour
retirer le code pour de bon : supprimer `lib/widgets/festive/`,
`assets/festive/`, `lib/widgets/launch/festive_intro.dart` et leurs tests,
puis enlever les appels `Festive…`, la ligne de `pubspec.yaml` (un
`git grep -in festive` les liste tous) et `backdrop` dans `onset_shell.dart`.
