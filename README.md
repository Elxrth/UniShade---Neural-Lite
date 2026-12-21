# Neural Lite (unishade.neural)

Add-on Unishade expérimental : un très petit réseau de neurones (2-3 convolutions, style ESPCN) qui ajoute du détail
à l'image du jeu pour un coût très faible. Volontairement basse qualité. Ce n'est PAS DLSS 5 : pas de vecteurs de
mouvement, pas de génération d'images, le jeu ne tourne pas à plus basse résolution.

## Comment ça marche
1. Un compute shader réduit l'image du jeu (côté le plus long : 320 / 480 / 640 px selon « Quality »).
2. Le réseau (neural-lite.onnx, ONNX Runtime + DirectML) la reconstruit en 2x, sur un thread à part. Il peut avoir
   1-2 images de retard, sans effet sur la fluidité.
3. detail = sortie du réseau - agrandissement bilinéaire de son entrée.
4. image finale = image actuelle du jeu + Strength x detail. Seul le détail vient du réseau, jamais l'image entière :
   pas de fantôme ni de décalage même si le réseau est en retard.

## Contenu
```
unishade.neural/
├── addon.ini            métadonnées (Id, Api=1, Library=Neural.dll)
├── icon.png
├── Neural.dll           l'add-on (compilé depuis src/, MinGW-w64)
├── neural-lite.onnx     réseau intégré (agrandissement bilinéaire + léger unsharp, pas entraîné)
├── network.json         (créé quand on charge un réseau depuis le menu ; utilisé à chaque démarrage)
├── onnxruntime.dll      copiés depuis unishade.depth
├── DirectML.dll
├── build.sh             recompile Neural.dll (MinGW-w64)
├── networks/
│   ├── FORMAT.md        le format JSON d'un réseau (couches, poids)
│   ├── default.json     le réseau intégré, en JSON
│   └── example-residual.json   réseau résiduel 3 couches, neutre au départ
├── src/
│   ├── neural_addon.cpp
│   ├── network_json.h       JSON -> modèle ONNX (testé contre une référence numpy)
│   ├── unishade_addon.h     copie allégée du header officiel (mêmes structures)
│   ├── ort/                 en-têtes C d'ONNX Runtime 1.24.4
│   └── CMakeLists.txt       pour compiler avec Visual Studio
└── tools/
    ├── make_placeholder_model.py   regénère neural-lite.onnx
    ├── train.py                    entraîne un petit réseau (PyTorch) et l'écrit en JSON
    ├── test_converter.cpp          convertisseur JSON -> ONNX en ligne de commande
    └── test_network.py             tests du convertisseur (numpy + onnxruntime)
```

## Réseau en JSON
Menu Unishade > Neural Lite > « Load network (.json)... » : le fichier est vérifié, copié en `network.json` dans le
dossier de l'add-on, et utilisé dès l'image suivante puis à chaque démarrage. « Reload network.json » relit le fichier
après modification, « Use the built-in network » revient au réseau intégré. Un réseau invalide ne remplace pas le
réseau en cours : le menu affiche l'erreur et le numéro de la couche. Format : `networks/FORMAT.md`.

## Réglages dans le menu Unishade
- Effect : Strength, Mode (ajouter le détail / remplacer l'image), View (normal / détail seul / sortie du réseau).
- Network : Quality (320 / 480 / 640 / 960 px), Network input (sRGB / lumière linéaire), Estimates per second.
- Detail : Largest detail, Noise gate, Color detail, Detail in shadows, Detail in highlights.

## Limites connues
- Pas encore testé dans Unishade : compilé et vérifié (exports, structures, convertisseur JSON), pas exécuté.
- SDR seulement (l'add-on se met de côté si le jeu est en HDR).
- L'entrée/sortie du réseau passe par le processeur (quelques Mo par estimation). À améliorer si ça pèse.
- La fenêtre de choix de fichier bloque le menu le temps qu'elle est ouverte.
- Le réseau intégré n'ajoute qu'un peu de netteté : pour un vrai gain, entraîner avec tools/train.py.
