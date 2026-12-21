Format d'un réseau (network.json)
Un fichier JSON décrit le réseau entier : ses couches, dans l'ordre, avec leurs poids. Neural Lite le convertit en
modèle ONNX au chargement. Les erreurs (nombre de poids faux, couche inconnue...) s'affichent dans le menu, avec le
numéro de la couche, et le réseau en cours reste actif.
```json
{
  "format": "unishade-neural/1",
  "name": "Mon réseau",
  "layers": [ ... ],
  "output": "nom_d_un_tenseur"     // optionnel : par défaut, la sortie de la dernière couche
}
```
Le réseau reçoit `input` : l'image réduite, 3 canaux (rouge, vert, bleu), valeurs de 0 à 1. Il doit finir avec 3 canaux,
à 1x, 2x, 3x ou 4x la taille de l'entrée (la taille est suivie automatiquement par les couches). Une couche lit par
défaut la sortie de la couche d'avant ; `"input": "nom"` en choisit une autre, `"output": "nom"` nomme sa sortie
(sinon `t0`, `t1`... selon sa place). Un nom ne peut servir qu'une fois, et `input` et `output` sont réservés.
Couches
type	champs
`conv`	`out` (1-512), `kernel` (impair, 1-9, défaut 3), `padding` (`replicate` défaut, ou `zeros`), `weight`, `bias` (optionnel, 0 par défaut), `activation` (`none` défaut, `relu`, `leaky_relu` + `alpha`, `sigmoid`, `tanh`), `in` (optionnel : vérifié)
`pixel_shuffle`	`factor` (2-4) : divise les canaux par factor², agrandit d'autant (comme PyTorch `PixelShuffle`)
`resize`	`factor` (2-4), `mode` (`bilinear` défaut ou `nearest`)
`add`	`inputs`: deux noms de tenseurs de même forme
`clamp`	`min` (0), `max` (1)
`activation`	`function`: `relu`, `leaky_relu`, `sigmoid`, `tanh`
Poids d'une couche `conv`
`weight` : tous les nombres à plat, dans l'ordre `[sortie][entrée][ligne][colonne]` (comme `conv.weight` de PyTorch),
soit `out * in * kernel * kernel` nombres. Des listes imbriquées `[[[[...]]]]` sont acceptées aussi. `bias` : `out` nombres.
Réseaux fournis
`default.json` : le réseau intégré (agrandissement bilinéaire + léger unsharp), pour voir un exemple complet.
`example-residual.json` : 3 couches + connexion résiduelle, au point de départ neutre (dernière couche à zéro).
`tools/train.py` entraîne exactement cette forme et l'écrit dans ce format.
Modèles que le réseau doit être
Résiduel (recommandé) : `sortie = bilinéaire(entrée) + résidu`. En mode « Add detail », l'add-on calcule
`détail = sortie - bilinéaire(entrée)`, donc seul le résidu compte.
Image complète (style, débruitage...) : choisir le mode « Replace picture ».
Entraîné en lumière linéaire : réglage « Network input » sur « Linear light ».
Limites
Taille du fichier : 256 Mo. Agrandissement maximal : 4x. Le coût vient surtout de `out` x `kernel`² x taille de l'image
réduite (réglage « Quality ») : gardez 16 à 32 canaux.
