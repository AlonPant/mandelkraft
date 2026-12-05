# Prochaines etapes du projet Mandelkraft

Etat : le dossier `phases/` couvre les volets 1 a 304 (kits 1 a 30400). Le cycle alphabetique ouvert au volet 278 (nouveau depart sur la lettre a, avec un volet double a pour 278-279) s'acheve au volet 304 sur la lettre z ; le cycle precedent s'etait acheve au volet 277 avec la famille zouave.

Phases livrees recemment :

- `monolithes_suivants_272.md/.txt` : volet 272 (kits 27101 a 27200, lots 2710 a 2719) - familles vibratoire, vibreur, vicomte, vidage, vide, vieux, vif, vigilance, vigogne, vilain.
- `monolithes_suivants_273.md/.txt` : volet 273 (kits 27201 a 27300, lots 2720 a 2729) - familles village, ville, vinaigre, vinaigrette, vinyle, vipere, virgule, virologe, viscere, visiere.
- `monolithes_suivants_274.md/.txt` : volet 274 (kits 27301 a 27400, lots 2730 a 2739) - familles vison, vista, vivace, vivant, vive, vivier, vociferation, voyelle, vrac, vrille.
- `monolithes_suivants_275.md/.txt` : volet 275 (kits 27401 a 27500, lots 2740 a 2749) - familles wagon, wagonnet, weekend, western, wharf, whisky, winch, xebec, xenon, xerus.
- `monolithes_suivants_276.md/.txt` : volet 276 (kits 27501 a 27600, lots 2750 a 2759) - familles xylene, xylophone, yacht, yaourt, yeti, yod, yole, yourte, youyou, yucca.
- `monolithes_suivants_277.md/.txt` : volet 277 (kits 27601 a 27700, lots 2760 a 2769) - familles zebre, zebu, zenith, zigzag, zingueur, zinnia, zodiac, zone, zoologie, zouave.
- `monolithes_suivants_278.md/.txt` : volet 278 (kits 27701 a 27800, lots 2770 a 2779) - familles acacia, aeronef, aiguille, alize, alouette, ambre, amande, ancre, aneth, azalee (nouveau cycle, lettre a).
- `monolithes_suivants_279.md/.txt` : volet 279 (kits 27801 a 27900, lots 2780 a 2789) - familles arrosoir, artichaut, aubepine, auge, avocat, avaloir, avion, aurore, aulne, abeille (lettre a, deuxieme volet du cycle).
- `monolithes_suivants_280.md/.txt` au `monolithes_suivants_304.md/.txt` : volets 280 a 304 (kits 27901 a 30400, lots 2790 a 3039) - un volet par lettre de b a z, prefixes tous neufs verifies contre les 2700 familles deja livrees.

Chaque volet suit le gabarit etabli : 10 familles de 10 kits (suffixes sealkit, gatekit, logkit, pickkit, foldkit, markkit, guardkit, ledgerkit, drillkit, plankkit en rotation par famille), 6 tests headless par kit (8 cas pour le drillkit), dependances chainees a l'interieur d'une famille et ancrees sur le dernier kit de la famille homologue du volet precedent, ascii pur, CRLF, md et txt coherent ligne a ligne.

## Prochaines phases proposees (volet 305 et au-dela)

- Ouvrir un nouveau cycle : la sequence 278-304 a couvert a (deux volets) puis b a z ; le prochain volet repart sur la lettre a avec des prefixes neufs (verifier contre tous les cycles anterieurs, ex. abattis, acacia, aeronef...).
- Verifier mecaniquement chaque nouveau volet : numerotation continue des kits, unicite des noms contre les kits livres, ancres = derniers kits du volet precedent apparies par index de famille, md/txt identiques, ascii pur hors tiret long.
- Tenir un index global des familles (prefixe, theme, volet, plage de kits) pour tracer les reutilisations de prefixes entre cycles et eviter les collisions de noms au sein d'un meme cycle.

## Idees de developpement

- Porte de sortie par volet : un rapport de fin de volet (100/100 kits, verdict kit par kit) genere a cote du volet pour tracer la completion sans lire les 846 lignes.
- Matrice de dependances : extraire automatiquement le graphe learningkit -> kit 1 -> ... -> kit 10 de chaque famille et signaler toute reference inconnue avant livraison.
- Echo des volets dans `volets/` : le miroir 100 kits par volet du dossier `volets/` s'arrete au volet 251 ; prolonger le miroir pour les volets 252 a 304 afin de garder l'index global coherent.
- Documentation des regles et de la batterie de verification : voir `INSTRUCTIONS_CORRECTIONS_AGENTS.md` dans le meme dossier (gabarit, ancres par index de famille, procedures de correction, anomalies heritees du cluster 80/81/82).
- Echantillon d'exec : pour chaque nouveau volet, executer un kit temoin (le sealkit de la famille 1) dans Godot headless pour prouver que le gabarit reste installe avant de produire les 99 autres.
