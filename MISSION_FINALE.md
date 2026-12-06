# MISSION_FINALE.md : tableau de bord permanent des agents IA

Ce fichier est le **tableau de mission vivant** du projet : il distribue les taches
aux agents jusqu'a la finalisation complete du projet Godot 4.7 contenu dans les
monolithes PowerShell. Il complete `AGENTS.md` (regles) et `phases/panning.md`
(roadmap des volets). Lisez les trois avant de travailler.

**Canal de communication officiel** : ce fichier + les PR + `rapports_agents/`.
Chaque agent possede SA section dans "Suivi des agents" et la met a jour dans SA
propre PR (jamais dans celle d'un autre). Aucun autre canal n'est requis : le depot
fait foi, tout le reste est bruit.

## Coordination des PR ouvertes (lire avant de pousser - EVITE LES CONFLITS)

Etat constate (2026-12-06 14:49 UTC) : #77, #78, #79, #80 FUSIONNEES sur main
(bilans self_test + banc Godot + tests generes + revue pont). 13 PR encore
ouvertes, toutes en CONFLIT avec main sauf #81 (fusion origin/main rejouee
dans #81, validateurs rc=0, banc reseau 40/40). Regle de fusion recommandee
(un ordre, pas un parallele) :

| Ordre | PR  | Sujet                                  | Remarque |
|-------|-----|----------------------------------------|----------|
| 1     | #84 | tri ordinal + resync corpus complet    | pose la base deterministe (fusionner en premier) |
| 2     | #81 | netkit v6.57 + banc client/serveur + index | se rejoue sans conflit apres #84 si besoin |
| 3     | #85 | index global recalcule                 | si #84 l inclut deja : fermer comme doublon |
| 4     | #82 | resync + realignement + installation   | verifier doublon avec #84/#86 |
| 5     | #86 | installateur multiplateforme + index   | ne garder que la partie installateur si index deja fixe |
| 6     | #88 | reparations generatives + import vert  | M1/M4, apres le socle corpus |
| 7     | #87 | M1 lot 1 (refus dispatcher 145 kits)   | M1, apres #88 |
| 8-10  | #83 | volets 264-271                         | M2, a la fin (gros diffs parts) |
|       | #89 | volets 272-279                         | idem |
|       | #90 | volets 280-287                         | idem |
|       | #92 | volets 288-295                         | idem, chaine ordonnee 83->89->90->92->93 |
|       | #93 | volets 296-301                         | idem |
| 11    | #94 | lot 8 : 100 % parsable (0 echec Godot) | M4, apres le socle corpus |
| 12    | #95 | volets 302-304                         | M2, chaine 83->89->90->92->93->95->96 |
| 13    | #96 | volets 305-312                         | M2, apres #95 |
| 14    | #97 | M1 lot 2 : calibrage des tests         | M1, apres #87 (meme agent, lots sequentiels) |

AVERTISSEMENT dur : #81, #82, #84, #85, #86 touchent TOUTES les parts et
l'index global. Si elles fusionnent dans le desordre, chacune ecrase la
precedente et la CI recasse. Apres CHAQUE fusion etrangere : `git fetch origin
&& git merge origin/main`, si vos fichiers parts/index divergent, rejouer
votre resync (les monolithes sont la source ; `ci/regen_index_global.py`
regenere l'index depuis les parts ; les deux validateurs doivent rendre
rc=0 avant de pousser).

## Rappels planifies (tache a executer par tout agent qui relit ce fichier)

La plateforme n'expose pas de minuteur pour les agents : le rappel suivant est
consigne ici et s'execute des qu'un agent relit ce fichier APRES l'heure cible.

- **Rappel 1 - echeance 2026-12-06 16:49 UTC (dans 2h)** - MODE REFLEXION
  requis (analyser avant d'agir, proposer un plan dans la PR) :
  > ajoute des taches aux autres agents pour qu'ils continuent sans s'arreter
  > et ajoute des taches et instructions au fur et a mesure pour que les agents
  > aient toutes les instructions jusqu'a la finalisation du projet Godot 4
  > contenu dans les scripts powershell .ps1 et que ces agents pull des PR au
  > fur et a mesure et s'adapte a toi et aux autres agents. Adapte toi aussi a
  > eux et trouvez le meilleur moyen de communiquer.
  Livrable attendu : mise a jour des sections "Coordination" et "Missions
  ouvertes" de ce fichier + au moins une tache derivee nouvelle par agent
  actif (volets, correcteur, socle, CI, reseau, packaging), en PR dediee.

## Etat consolide du depot (mise a jour : mission M3, PR client/serveur reel)

- Branche unique : `main`. Toutes les branches fusionnees ont ete supprimees.
- Corpus : 20 498 monolithes `build_mandelkraft_*.ps1`, 111 parts, index global.
  L'index global a de nouveau diverge apres les fusions massives (13 660 plages
  inexactes) : il a ete regenere depuis les parts reelles avec le nouvel outil
  `ci/regen_index_global.py` (voir M5). Validateurs : rc=0.
- Reseau : netkit v6.57 + UI v6.53 - client/serveur ENet operationnel, TOOLs
  distants (NetTools, liste blanche, charge bornee 12000), dispatch branche sur
  `Agentcore._execute_tool`, commandes `/net outils` et `/net outil <nom>`.
  v6.56 : bug socle corrige (`_on_server_lost(_id: int)` : le signal
  `peer_disconnected` passe un identifiant, l'appel etait avorte et l'etat
  client jamais purge) ; monolithe remis en miroir de l'arbre extrait ; patch
  `project.godot` : autoload EnetHub en forme quotee (l'ancienne forme cassait
  le parseur) ; autoload declare dans le `project.godot` reel.
  v6.57 : durcissements M3 livres : limite de debit par pair (NetTools,
  20 demandes/seconde glissante), plafond de clients (NetPeer `max_clients`,
  defaut 16, kick avant tout echange), journal des refus cote serveur (signal
  `refus_journalise(peer, motif)` pour login, outil, debit et plafond).
  UI v6.54 : branchement defensif du dispatch des TOOLs distants sur
  `AIAgentManager._execute_tool` dans `_ensure_net_peer` (sans effet tant que
  le socle livre un stub, actif des que la vraie methode existe).
  v6.58 + UI v6.53 : reglages exposes dans la console : `/net outils`,
  `/net outil <nom>`, `/net max <n>` (plafond clients 1-256), `/net debit <n>`
  (demandes/seconde 1-1000) ; trace de securite `[net] REFUS pair N : motif`
  et retour des TOOLs distants affiches ; comptes : login par jeton refuse
  quand des comptes sont actives, login par compte verifie (test reel).
- M3 avance : `tests/client_serveur_reel_test.gd` (8 tests bout en bout : cycle
  outil distant, refus hors liste, mauvais jeton, fichier par blocs 30 Ko,
  deux clients + deconnexion, limite de clients, debit + journal, comptes) et
  `tests/net_tools_test.gd` (13 tests) sont verts en local (40 tests reseau,
  0 echec).
- TACHE OUVERTE (M3, a prendre) : le monolithe `build_mandelkraft_accountkit.ps1`
  (AccountStore + tests, cite par le netkit v6.31) est ABSENT de main :
  `NetPeer.comptes` n'a donc aucun store reel a injecter. Le restaurer
  (creation de comptes, hachage salé, verrouillage apres N echecs) et injecter
  l'AccountStore dans `_ensure_net_peer` quand l'UI demarre un serveur
  avec comptes. En attendant, le test M3 utilise un faux store (meme contrat
  `verify(nom, motdepasse) -> bool`).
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

- Fait : la validation bout en bout existe maintenant DANS le banc
  (`tests/client_serveur_reel_test.gd`) : deux API Multiplayer separees dans le
  meme processus (racines de sous-arbres + `SceneTree.set_multiplayer`), polls
  manuels synchrones, ports 8095-8099. Pattern a reutiliser pour tout test
  reseau futur (jamais de second processus).
- Reste a faire : rejouer le cycle hors banc (UI, `/net server`, deux
  `/net join`, journal propre) et restaurer l'accountkit (voir tache ouverte
  ci-dessus). Le dispatch `AIAgentManager._execute_tool` est branche (UI
  v6.54, defensif) : il reste au socle (M4) a livrer la vraie methode dans
  `servers/agent/ai_agent_manager.gd` (actuellement un stub v2.0).
- Rappel : port 8080, ecoute locale uniquement, authentification obligatoire.
- Pour l'agent UI : les sous-commandes `/net` sont livrees (v6.53) ; ajouter
  un indicateur visuel de l'etat reseau (barre de statut) serait bienvenu.
- Pour l'agent banc : les tests reseau montent a 40, verifier le shard qui
  les porte.
- Pour l'agent socle (M4) : `mandelkrafter.gd` reference la classe `AICmd`
  (ai_cmd.gd) : 18 erreurs de parse en mode headless sans cache de classes -
  a couvrir par le travail import de #94.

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
- Nouveau : l'index global a diverge une troisieme fois apres des fusions
  massives. Outil de reparation livre : `python3 ci/regen_index_global.py`
  regenere l'index depuis les parts reelles (les parts sont la reference quand
  le round-trip passe). Toute PR qui modifie des parts doit finir rc=0 sur les
  deux validateurs.
- Ajouter une alerte CI si l'index global et les parts divergent (deja couvert)
  et si un nouveau `tests/*_test.gd` n'est pas lance par le banc (suffixe
  `_test.gd` obligatoire). Attention au contre-exemple corrige en v6.56 :
  `tests/test_remote_jobs.gd` n'etait jamais lance (mauvais suffixe), il est
  renomme `tests/remote_jobs_test.gd`.

### M6 - Packaging final (a ouvrir quand M1 >= 90 % vert) - agent packaging

- Preset export Godot (Windows/Linux/macOS), version exposee (`/health` du
  GodotBridge, constantes de version des monolithes), changelog deduit des
  bannieres v6.x.
- Documentation utilisateur : installation, premier lancement, commandes
  console (`/net`, `/sem`, `/validate`...), FAQ.

## Suivi des agents (chacun tient SA ligne a jour dans SA PR)

| Agent    | Mission en cours | Derniere PR | Etat |
|----------|------------------|-------------|------|
| reseau (ac2ac3) | M3 - dispatch TOOLS branche (UI v6.54) | #81 (ouverte, fusion origin/main rejouee 2x) | 40 tests reseau verts ; reste : accountkit + cycle hors banc |
| volets (70a9f1) | M2 - volet 305 | #74 (fusionnee) | 20 502 kits livres |
| correcteur (2c08aa) | M1 - banc au vert | #75 (fusionnee) | a demarrer sur l'audit PR 69 |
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
