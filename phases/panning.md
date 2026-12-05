# Prochaines etapes du projet Mandelkraft

Etat : le dossier `phases/` couvre les volets 1 a 277 (kits 1 a 27700). Le cycle alphabetique en cours (ouvert vers le volet 262) s'acheve au volet 277 avec la famille zouave ; les cycles precedents montrent que la sequence repart ensuite sur la lettre a.

Phases livrees recemment :

- `monolithes_suivants_272.md/.txt` : volet 272 (kits 27101 a 27200, lots 2710 a 2719) - familles vibratoire, vibreur, vicomte, vidage, vide, vieux, vif, vigilance, vigogne, vilain.
- `monolithes_suivants_273.md/.txt` : volet 273 (kits 27201 a 27300, lots 2720 a 2729) - familles village, ville, vinaigre, vinaigrette, vinyle, vipere, virgule, virologe, viscere, visiere.
- `monolithes_suivants_274.md/.txt` : volet 274 (kits 27301 a 27400, lots 2730 a 2739) - familles vison, vista, vivace, vivant, vive, vivier, vociferation, voyelle, vrac, vrille.
- `monolithes_suivants_275.md/.txt` : volet 275 (kits 27401 a 27500, lots 2740 a 2749) - familles wagon, wagonnet, weekend, western, wharf, whisky, winch, xebec, xenon, xerus.
- `monolithes_suivants_276.md/.txt` : volet 276 (kits 27501 a 27600, lots 2750 a 2759) - familles xylene, xylophone, yacht, yaourt, yeti, yod, yole, yourte, youyou, yucca.
- `monolithes_suivants_277.md/.txt` : volet 277 (kits 27601 a 27700, lots 2760 a 2769) - familles zebre, zebu, zenith, zigzag, zingueur, zinnia, zodiac, zone, zoologie, zouave.

Chaque volet suit le gabarit etabli : 10 familles de 10 kits (suffixes sealkit, gatekit, logkit, pickkit, foldkit, markkit, guardkit, ledgerkit, drillkit, plankkit en rotation par famille), 6 tests headless par kit (8 cas pour le drillkit), dependances chainees a l'interieur d'une famille et ancrees sur le dernier kit de la famille homologue du volet precedent, ascii pur, CRLF, md et txt coherent ligne a ligne.

## Prochaines phases proposees (volet 278 et au-dela)

- Ouvrir le cycle suivant : 10 familles a choisir sur la lettre a (verifier contre les prefixes deja livres dans les cycles anterieurs, ex. abattis, absides, acajou, acces...), puis poursuivre lettre par lettre.
- Verifier mecaniquement chaque nouveau volet : numerotation continue des kits, unicite des noms contre les kits livres, ancres = derniers kits du volet precedent apparies par index de famille, md/txt identiques, ascii pur hors tiret long.
- Tenir un index global des familles (prefixe, theme, volet, plage de kits) pour tracer les reutilisations de prefixes entre cycles et eviter les collisions de noms au sein d'un meme cycle.

## Idees de developpement

- Porte de sortie par volet : un rapport de fin de volet (100/100 kits, verdict kit par kit) genere a cote du volet pour tracer la completion sans lire les 846 lignes.
- Matrice de dependances : extraire automatiquement le graphe learningkit -> kit 1 -> ... -> kit 10 de chaque famille et signaler toute reference inconnue avant livraison.
- Echo des volets dans `volets/` : le miroir 100 kits par volet du dossier `volets/` s'arrete au volet 251 ; prolonger le miroir pour les volets 252 a 277 afin de garder l'index global coherent.
- Echantillon d'exec : pour chaque nouveau volet, executer un kit temoin (le sealkit de la famille 1) dans Godot headless pour prouver que le gabarit reste installe avant de produire les 99 autres.
