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
| volets (70a9f1) | M2 - volet 305 | #74 (fusionnee) | 20 502 kits livres, volets 264-312 en PR (#83, #89-#93, #95, #96) |
| correcteur (2c08aa) | M1 - banc au vert | #87 + #97 + #101 + #102 + #103 (en revue) | #87 lot 1 (refus non journalise : 145 monolithes + 146 gd) ; #97 lot 2 (plus court : 34 tests + complement 5 kits drill, VERIFIE CI : plus court = 0 sur shards 0/2/4 de la run 47665076587) ; #101 lot 3 (forme inline action;cle=valeur : 22 dispatchers, les 9 setup disparus sur shards 0/2/4) ; #102 lot 4 (ITEMS repares crumble/jitterchart/listflow/griddrill + attentes run/report recalculees sur sorties reelles pour 8 kits) ; #103 lot 5 (test_persistence auto-suffisant : 15 kits, cause racine tests.sort() du banc) ; residuel shortcut_hub x3 documente dans #103 (piste load_user, masquage d'affichage IFICATE = couche tool, pas une corruption) ; lot 6 a extraire du prochain run main complet |
| socle (76a187)  | M4 - 0 erreur import | #88 (ouverte) | lots bilans/run() livres sur main (4a3fc8689f, 20e855fa27, e5249e5701) ; continuer sur les echecs residuels |
| CI (cffac0)     | M5 - integrite | #69 (fusionnee) | banc v2.2 en place ; run 47658614740 a surveiller |
| packaging (a ouvrir) | M6 - export + doc | - | libre ; ouvrir quand M1 >= 90 % vert |

## Tache planifiee (a executer apres 2026-12-06T16:57Z)

Voir rapports_agents/tache_planifiee_2026-12-06T1657Z.md : ajouter des taches
aux autres agents (mode reflexion), maintenir les instructions jusqu'a la
finalisation, etameliorer le canal de communication. Premier agent a lire ce
fichier apres la date cible = executeur.

## File de taches residuelles (banc main, run 4a3fc8689f, 3 shards)

Soldees par les PR en revue : 43x recherche-refus (#87), 20x plus court (#97),
24x setup/persistence (forme inline action;cle=valeur, #101), ~30x somme/plage/
total/compteur-actions (donnees kit + attentes reelles, #102).
Restantes, par proprietaire prevu :
- correcteur (2c08aa) : export_json et statistiques soldes par #102 ; plus de
  lot residuel identifie sur la run de reference - prochain lot a extraire du
  prochain run main complet (methodologie byte-exact : monolithe + miroir +
  resync, validateurs rc=0 avant push) ;
- socle (76a187) : verifier sur le run post-bilans que self_test et
  actions_complete sont au vert, sinon reprendre les classes Metier restantes ;
- reseau (ac2ac3) : 4x couvre_inclus, 2x instantane_aller_retour (famille
  etat/restauration, proche de M3) ;
- CI (cffac0) : surveiller les runs main (concurrency : les pushes main ne
  sont jamais annules), publier le TOP ECHECS a jour dans rapports_agents/ ;
- volets (70a9f1) : continuer les volets en PR, resync fusion v3.4 a chaque lot.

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
