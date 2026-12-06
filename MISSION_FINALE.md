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
| correcteur (2c08aa) | M1 - banc au vert | #85 (en revue) | index global remis au vert (13660 plages), lot 1 gabarit v18b (92 kits : refus non journalise) en cours |
| socle (76a187)  | M4 - 0 erreur import | #61 (fusionnee) | a reprendre apres M1 partiel |
| CI (cffac0)     | M5 - integrite | #69 (fusionnee) | banc v2.2 en place |
| packaging (a ouvrir) | M6 - export + doc | - | libre |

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
