# Prochaines etapes du projet Mandelkraft

Etat : le dossier `phases/` couvre les volets 1 a 271 (kits 1 a 27100). Les phases suivantes sont livrees :

- `monolithes_suivants_272.md/.txt` : volet 272 (kits 27101 a 27200, lots 2710 a 2719) - familles vibratoire, vibreur, vicomte, vidage, vide, vieux, vif, vigilance, vigogne, vilain.
- `monolithes_suivants_273.md/.txt` : volet 273 (kits 27201 a 27300, lots 2720 a 2729) - familles village, ville, vinaigre, vinaigrette, vinyle, vipere, virgule, virologe, viscere, visiere.
- `monolithes_suivants_274.md/.txt` : volet 274 (kits 27301 a 27400, lots 2730 a 2739) - familles vison, vista, vivace, vivant, vive, vivier, vociferation, voyelle, vrac, vrille.

Chaque volet suit le gabarit etabli : 10 familles de 10 kits (suffixes sealkit, gatekit, logkit, pickkit, foldkit, markkit, guardkit, ledgerkit, drillkit, plankkit en rotation par famille), 6 tests headless par kit (8 cas pour le drillkit), dependances chainees a l'interieur d'une famille et ancrees sur le dernier kit de la famille homologue du volet precedent, ascii pur, CRLF, md et txt coherent ligne a ligne.

## Prochaines phases proposees (volet 275 et au-dela)

- Poursuivre la sequence alphabetique apres `vrille` : familles candidates a verifier contre les prefixes livres (ex. wagon, xerus, xylophone, yaourt, yacht, ylang, zebre, zenith, zigzag, zingueur) pour couvrir les volets 275 et 276.
- Verifier mecaniquement chaque nouveau volet : numerotation continue des kits, unicite des noms contre les 19900 kits livres, ancres = derniers kits du volet precedent, md/txt identiques, ascii pur hors tiret long.
- Tenir un index global des familles (prefixe, theme, volet, plage de kits) pour eviter les reutilisations non voulues de prefixes entre volets eloignes.

## Idees de developpement

- Porte de sortie par volet : un rapport de fin de volet (100/100 kits, verdict kit par kit) genere a cote du volet pour tracer la completion sans lire les 846 lignes.
- Matrice de dependances : extraire automatiquement le graphe learningkit -> kit 1 -> ... -> kit 10 de chaque famille et signaler toute reference inconnue avant livraison.
- Echo des volets dans `volets/` : le miroir 100 kits par volet du dossier `volets/` s'arrete au volet 251 ; prolonger le miroir pour les volets 252 a 274 afin de garder l'index global coherent.
- Echantillon d'exec : pour chaque nouveau volet, executer un kit temoin (le sealkit de la famille 1) dans Godot headless pour prouver que le gabarit reste installe avant de produire les 99 autres.
