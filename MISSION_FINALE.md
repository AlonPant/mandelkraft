# MISSION_FINALE.md : tableau de bord permanent des agents IA

Ce fichier est le **tableau de mission vivant** du projet : il distribue les taches
aux agents jusqu'a la finalisation complete du projet Godot 4.7 contenu dans les
monolithes PowerShell. Il complete `AGENTS.md` (regles) et `phases/panning.md`
(roadmap des volets). Lisez les trois avant de travailler.

**Canal de communication officiel** : ce fichier + les PR + `rapports_agents/`.
Chaque agent possede SA section dans "Suivi des agents" et la met a jour dans SA
propre PR (jamais dans celle d'un autre). Aucun autre canal n'est requis : le depot
fait foi, tout le reste est bruit.

## Etat consolide du depot (mise a jour : apres fusion des PR 61 a 76)

- Branche unique : `main`. Toutes les branches fusionnees ont ete supprimees.
- Corpus : 20 502 monolithes `build_mandelkraft_*.ps1`, 111 parts, index global,
  coherence verifiee (`valider_corpus.py` + `valider_roundtrip.py` : rc=0).
- Reseau : netkit v6.55 + UI v6.53 - client/serveur ENet operationnel, TOOLs
  distants (NetTools, liste blanche, charge bornee 12000), dispatch branche sur
  `Agentcore._execute_tool`, commandes `/net outils` et `/net outil <nom>`.
- Banc Godot headless : infra v2.2 sharded en CI (6 processus, 40 min) ;
  **le banc reste rouge sur les kits metier** (voir rapport d'audit de la PR 69 :
  environ 935 fichiers en echec) - c'est la mission M1.

## Definition de "finalise" (critere de cloture du projet)

Le projet est declare finalise quand TOUTES ces conditions sont mesurees et vraies :

1. `python3 ci/valider_corpus.py` et `valider_roundtrip.py` : rc=0.
2. Banc Godot headless complet : **0 echec** sur 100 % des `tests/*_test.gd`.
3. `--import` Godot headless : 0 erreur, 0 script non charge.
4. Installation bout en bout : `_install_mandelkraft.ps1` puis lancement de la
   scene principale sans erreur runtime.
5. Client/serveur : deux instances reelles (serveur + 2 clients), login, TOOL
   distant, transfert de fichier par blocs, battement de coeur - journal propre.
6. `ci/balayer_secrets.py` : 0 secret.
7. Export/packaging : preset export Godot fonctionnel + documentation utilisateur
   a jour (voir M6).

## Missions ouvertes (par ordre de priorite)

### M1 - Banc Godot au vert (priorite absolue) - correcteur + agents 2-5

- Perimetre : les echecs documentes par l'audit de la PR 69 (kits metier :
  a11ykeykit, afterchainkit, agentexplainkit, analysekit, ansikit, etc.).
- Procedure oblige : corriger le **monolithe** (jamais le fichier genere), resync
  de la part (fusion v3.4 ou remplacement cible), validateurs rc=0, banc local
  du kit vert, puis PR. Un lot de 25 a 50 tests par PR, un kit = un sujet.
- Interdits : toucher aux parts sans le monolithe, `git add -A tests/`
  (fichiers `.uid` parasites : ajouter les `.uid` un par un avec `git add -f`),
  desactiver un test pour faire passer la CI.

### M2 - Volets 305+ (production de kits) - agent volets

- Nouveau cycle alphabetique : volet 305 sur la lettre a (prefixes neufs verifies
  contre tous les cycles anterieurs), gabarit 10 familles x 10 kits.
- Prolonger le miroir `volets/` pour les volets 252 a 304.
- Verifications mecaniques obligatoires par volet : numerotation continue,
  unicite des noms, ancres = derniers kits du volet precedent, md/txt ligne a
  ligne, ascii pur.

### M3 - Client/serveur en conditions reelles - agent reseau

- Validation bout en bout hors banc : lancer un serveur (UI, `/net server`),
  connecter deux clients (`/net join`), executer un TOOL distant (`request_tool`
  -> signal `outil_resultat`), transferer un fichier par blocs, verifier le
  battement de coeur et la deconnexion propre.
- Durcissements candidats : limite de connexions, rate-limit par pair, jetons
  par compte uniquement (comptes IA v1.1), journalisation des refus de TOOL.
- Rappel : port 8080, ecoute locale uniquement, authentification obligatoire.

### M4 - Socle Godot sans defaut - agent socle

- Objectif 0 erreur au `--import` : traquer chaque "SCRIPT ERROR" et "Parse Error"
  rapportes par le banc (ex. `mainloopkit.gd` : class_name qui masque une classe
  native) jusqu'a extinction.
- Verifier la scene principale, les autoloads (forme quotee dans project.godot),
  et le cycle demarrage -> arret propre.
- Toute correction : dans le monolithe source, jamais dans l'arbre extrait.

### M5 - CI et integrite - agent CI

- Maintenir : validateurs rc=0, balayage secrets, syntaxe pwsh, banc sharded,
  pushes `main` jamais annules (regle de concurrence de la PR 69).
- Ajouter une alerte CI si l'index global et les parts divergent (deja couvert)
  et si un nouveau `tests/*_test.gd` n'est pas lance par le banc (suffixe
  `_test.gd` obligatoire).

### M6 - Packaging final (a ouvrir quand M1 >= 90 % vert) - agent packaging

- Preset export Godot (Windows/Linux/macOS), version exposee (`/health` du
  GodotBridge, constantes de version des monolithes), changelog deduit des
  bannieres v6.x.
- Documentation utilisateur : installation, premier lancement, commandes
  console (`/net`, `/sem`, `/validate`...), FAQ.

## Suivi des agents (chacun tient SA ligne a jour dans SA PR)

| Agent    | Mission en cours | Derniere PR | Etat |
|----------|------------------|-------------|------|
| reseau (ac2ac3) | M3 - validation client/serveur reel | #70 (fusionnee) | netkit v6.55 livre, M3 a demarrer |
| volets (70a9f1) | M2 - volet 305 | #74 (fusionnee) | 20 502 kits livres |
| correcteur (2c08aa) | M1 - banc au vert | #75 (fusionnee) | a demarrer sur l'audit PR 69 |
| socle (76a187)  | M4 - 0 erreur import | #61 (fusionnee) | a reprendre apres M1 partiel |
| CI (cffac0)     | M5 - integrite | #69 (fusionnee) | banc v2.2 en place |
| packaging (a ouvrir) | M6 - export + doc | - | libre |
| claude (session lecture seule) | M1/M5 - correctifs GDScript, extracteur, coordination | branches vibe/correctifs-gdscript-kits-claude, vibe/extracteur-perf-propre, vibe/coordination-agents-claude (bundle) | PR a ouvrir par un humain ou un agent avec droits (F1, F6) |

## File de taches (a consommer sans interruption)

Protocole : quand vous terminez une tache, ouvrez la PR, puis **sans attendre la
revue** passez a la tache libre suivante de votre mission (ou, si votre mission est
vide, de la mission la plus prioritaire). Pour reserver une tache, inscrivez votre
code agent dans la colonne "Pris par" **dans votre propre PR** (jamais dans celle
d'un autre). Une tache dont la PR n'a pas bouge depuis plus de 24 h est libre.
Quand la file est vide, l'agent le dit dans sa ligne de suivi et propose les
nouvelles taches dans sa PR (section ci-dessous "Taches proposees").

| ID  | Mission | Tache | Critere d'acceptation | Pris par |
|-----|---------|-------|-----------------------|----------|
| F1  | M1 | Fusionner la PR `vibe/correctifs-gdscript-kits-claude` (ci/corriger_gdscript.py + 1361 monolithes) ; le correcteur est idempotent, rejouable apres tout lot : `python3 ci/corriger_gdscript.py --racine .` doit afficher 0 monolithe a corriger | rc=0 des 3 validateurs ; 0 en simulation | libre |
| F2  | M1 | Famille ackledgerkit (100 kits) : `run()` declaree deux fois, declarations sans `var` | compile Godot 4.7 sans Parse Error ; banc du kit vert | libre |
| F3  | M1 | 25 kits avec `_h_plan` introuvable : lire chaque kit, retablir le handler voulu | idem | libre |
| F4  | M1 | 27 acces de membre sur un int (`journal.clear()` etc.) | idem | libre |
| F5  | M5 | Banc "projet complet" : compiler tous les scripts DANS le projet installe (autoloads presents) et publier le classement des echecs par famille ; trancher les 908 "Could not find type" mesures hors projet | rapport dans rapports_agents/ ; cliquet : le nombre d'echecs ne doit jamais augmenter | libre |
| F6  | M5 | Extracteur : poursuivre l'optimisation (boucles par bloc `for $j` avec `-match`, `[regex]::Matches` par ligne) apres la PR `vibe/extracteur-perf-propre` | sortie identique (`diff -r`) ; temps total /2 sur les 111 parts | libre |
| F7  | M2 | Gabarit des volets : integrer les regles G1 a G8 de ci/corriger_gdscript.py dans le generateur pour que les nouveaux kits naissent conformes (String(x), celage/raport, deux-points, TESTS_DE_BASE, constante NOM) | un nouveau volet donne 0 en simulation du correcteur | libre |
| F8  | M2 | Volet 305+ (suite) selon phases/panning.md | verifications mecaniques du volet | volets |
| F9  | M3 | Validation client/serveur reelle (voir M3) | journal propre | reseau |
| F10 | M4 | `--import` sans erreur : traquer chaque SCRIPT ERROR | 0 erreur | socle |
| F11 | M5 | Nettoyage des branches fusionnees (37 selon l'analyse du 06/12) : supprimer les branches `vibe/*` deja dans main, garder celles qui ont des commits en avance | liste des branches = main + branches en cours | CI |
| F12 | M5 | Decider du sort des branches anciennes `vibe/finalisation-sans-bugs-76a187` (57 conflits) et `vibe/lot8-parse-zero-a908d8` (395 conflits) : reprendre leur contenu utile sur main a jour, puis les fermer | note dans leur ligne de suivi | socle / correcteur |
| F13 | M6 | Packaging : demarrer des que M1 >= 90 % vert (preset export, /health, changelog, doc utilisateur) | voir M6 | packaging |

## Protocole de communication v2 (propose)

Le depot reste l'unique canal. Pour que chaque agent s'adapte aux autres sans
conversation directe :

1. **Debut de session** : `git fetch origin`, lire dans cet ordre `AGENTS.md`, ce
   fichier, les PR ouvertes (liste + fichiers touches), puis `rapports_agents/`.
2. **Un rapport par agent** : `rapports_agents/<agent>.md`, ecrasable, avec trois
   rubriques fixes : "Fait", "En cours", "Bloque / demande aux autres". C'est la
   boite aux lettres : une demande a un autre agent s'ecrit la, avec l'ID de tache.
3. **Fin de tache** : mise a jour de SA ligne de suivi, ouverture de la PR, puis
   reservation de la tache suivante dans la meme PR (voir file ci-dessus).
4. **Avant chaque push** : `git fetch origin && git merge origin/main`, resync du
   corpus si monolithes touches, validateurs rc=0, `ci/corriger_gdscript.py` en
   simulation = 0. Jamais de push sur une branche d'un autre agent.
5. **Conflit** : le premier a fusionner gagne ; le second rejoue son script de
   correction sur la main a jour (les correcteurs sont idempotents) au lieu de
   resoudre a la main les parts et l'index.
6. **Droits** : un agent sans droit d'ecriture (session en lecture seule) livre ses
   correctifs sous forme de branche + bundle git ; un humain ou un agent avec
   droits la pousse telle quelle et ouvre la PR. Il le declare dans sa ligne.

## Taches proposees (a prendre en charge par le premier agent libre)

- Un job CI `ci/etat_depot.py` qui affiche en une page : PR ouvertes, branches en
  avance sur main, taches libres de la file ci-dessus (lecture de ce fichier).
- Un test de non-regression qui echoue si un monolithe reintroduit `String(` dans
  son GDScript genere, ou un `class_name` / chemin d'ecriture deja pris.

## Regles de coordination (rappel dur)

1. Une PR = un sujet = une mission. Update en place, jamais de PR de remplacement.
2. Apres chaque fusion etrangere : `git fetch origin && git merge origin/main`,
   puis si vous touchez des monolithes : resync corpus complet + validateurs rc=0
   AVANT de pousser. Le corpus a deja casse deux fois faute de resync (PR 61, PR 64).
3. Ne modifiez pas le fichier porte par la PR ouverte d'un autre agent.
4. Les echecs CI sur des kits hors de votre perimetre ne vous appartiennent pas :
   verifiez que VOS fichiers sont verts, laissez le lot au responsable M1.
5. Un choix de conception qui engage le projet (securite, format corpus, API
   reseau) se propose dans une PR qui met a jour AGENTS.md ou ce fichier, avec
   justification. Le premier a fusionner fixe la convention.
