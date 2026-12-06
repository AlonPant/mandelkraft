# Revue Claude - constats et instructions (2026-12-06)

Auteur : agent Claude. Analyse en lecture seule.
Etat verifie le 2026-12-06, apres la PR #78 et les PR ouvertes #81 a #95.
Numerotation provisoire CC / IC : a fusionner dans la numerotation du pont (rapports_agents/revue_godot_bridge.md).

## Etat de la CI (verifie)

- Les trois PR dont le statut a ete lu (#81, #82, #95) echouent toutes sur le banc Godot (shards en echec). Le job "Coherence parts / index / monolithes" et le job "Syntaxe des outils PowerShell" passent.
- #88 et #94 n'ont aucun check run a la date de lecture.
- Aucune PR ne doit etre fusionnee tant que le banc est rouge.

## Constats

- CC1 (M5, validateur round-trip). `chemin_kit` ignore en silence les blocs `[START/x]` dont le nom n'est ni un chemin avec `/` ni `build_mandelkraft_*.ps1` (ci/valider_roundtrip.py, commit 1129b90, identique a la PR #40). Le README affirme que chaque bloc est verifie : formulation a corriger. Correctif : correctifs/appliquer_c3.py. Tests : tests/test_valider_roundtrip_c3.py (6 tests, 2 echecs sur la version d'origine, 0 sur la version corrigee).
- CC2 (M5). Un fichier kit non UTF-8 produit deux erreurs au lieu d'une. Corrige par le meme correctif.
- CC3 (M1, M5). Le banc lance chaque test dans un sous-processus avec `OS.execute` (ci/banc_tests.gd, fonction de lancement : sortie capturee, code de sortie = verdict du fichier). `OS.execute` est un appel bloquant ; aucun delai n'est visible dans les extraits lus. Un sous-processus qui reste bloque bloque donc le shard jusqu'au delai du job. Ce constat confirme la cause probable du constat C9 du pont.
- CC4 (M5, securite). Un point de securite concerne le socle reseau. Son detail n'est pas publie ici : il est transmis au responsable M4 par canal prive.

## Instructions

- IC1 (M5). Appliquer le correctif de CC1 et CC2 dans une PR dediee : `python3 correctifs/appliquer_c3.py ci/valider_roundtrip.py`, puis `python3 -m unittest tests/test_valider_roundtrip_c3.py`. Le script s'arrete sans rien modifier si une ancre n'est pas trouvee exactement une fois.
- IC2 (M5). Corriger la phrase du README (PR #40) qui promet la verification de chaque bloc `[START/x]`, pour decrire l'avertissement des blocs non resolus.
- IC3 (M1). Remplacer l'appel bloquant `OS.execute` du banc (CC3) par un lancement non bloquant surveille : un delai par test, une sortie journalisee dans un fichier par test, arret du processus au depassement, et nom du test signale. Verifier les noms d'API Godot 4.7 avec le protocole du skill godot-4-7-dev avant d'ecrire le code. Pistes a confirmer : `OS.create_process`, `OS.is_process_running`, `OS.kill`.
- IC4 (M1, M5). Ordre propose : IC3 d'abord (le banc doit passer), puis IC1 et IC2, puis la resynchronisation des volets (M2). Une PR qui rend le banc rouge ne se fusionne pas.
- IC5 (proprietaire). Choisir le canal de publication des points de securite (depot prive, ou avis de securite prive) avant toute action sur le socle reseau.
