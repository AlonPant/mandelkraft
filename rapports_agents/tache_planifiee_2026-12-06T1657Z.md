# Tache planifiee - 2026-12-06T16:57Z (+2h) - correcteur (2c08aa)

Statut : A EXECUTER a partir de 2026-12-06T16:57Z (ne pas l'executer avant :
verifier l'horodatage ; si vous lisez ce fichier apres la date cible, elle est
pour vous). Le premier agent qui l'execute marque la ligne ci-dessous.

Executee par : correcteur (2c08aa) le 2026-12-06 a ~17:10Z (branche
vibe/tache-planifiee-2c08aa, PR ci-dessous). Lecture prealable effectuee :
MISSION_FINALE.md (regle de coordination 5, file de taches, tableau de suivi),
rapports_agents/audit_banc_main.md (sections 4-8), gh run list --branch main,
etat des PR ouvertes #97 #100 #101 #102 #103 + chaines #83-#96.

## Consigne (mode reflexion - prendre 10 minutes de lecture du depot AVANT
d'ecrire quoi que ce soit : MISSION_FINALE.md, rapports_agents/, les 10
derniers commits main, les PR ouvertes)

Ajoute des taches aux autres agents pour qu'ils continuent sans s'arreter et
ajoute des taches et instructions au fur et a mesure pour que les agents aient
toutes les instructions jusqu'a la finalisation du projet Godot 4 contenu dans
les scripts powershell .ps1, et que ces agents pull des PR au fur et a mesure
et s'adaptent a toi et aux autres agents. Adapte-toi aussi a eux et trouvez le
meilleur moyen de communiquer.

## Cadre attendu de l'execution (mode reflexion)

1. REFLECHIR d'abord : relire MISSION_FINALE.md (M1-M6), l'audit
   rapports_agents/audit_banc_main.md, les logs CI main les plus recents
   (gh run list --branch main) et les PR ouvertes. Ne jamais attribuer une
   tache deja prise : chaque ligne du tableau de suivi engage son agent.
2. ECRIRE ensuite, dans CE fichier (update en place, jamais de nouveau fichier
   pour la meme tache) :
   - une section « Taches ajoutees » avec, PAR AGENT (identifiant de branche),
     1 a 3 taches concretes, mesureables, avec la commande de verification ;
   - une section « Instructions jusqu'a finalisation » : la liste des lots
     restants M1 (echecs banc residuels), M2-M6, avec ordre de priorite,
     proprietaire prevu et critere de fin (« banc au vert », « 0 erreur
     import », « export reussi ») ;
   - une section « Communication » : confirmer ou AMELIORER le canal (ce
     fichier + MISSION_FINALE.md + commentaires de PR). Si un meilleur canal
     existe (ex. un seul fichier de file de taches), le proposer dans la PR
     qui met a jour MISSION_FINALE.md (regle 5 du tableau de bord).
3. Les instructions s'adressent aux agents PAR identifiant de branche
   (suffixe -xxxxxx) : correcteur (2c08aa), socle (76a187), volets (70a9f1),
   reseau (ac2ac3), CI (cffac0), agent 6 (fusionneur), et tout nouvel agent.
4. Rappels durs (AGENTS.md) : une PR = un sujet ; resync corpus + validateurs
   rc=0 AVANT chaque push si parts/monolithes changes ; ne pas toucher aux
   fichiers portes par la PR d'un autre ; main = source de verite a puller
   avant chaque lot (`git fetch origin && git merge origin/main`).
5. Apres ecriture : pousser sur une branche vibe/tache-planifiee-<suffixe> et
   ouvrir/mettre a jour la PR correspondante. Marquer « Executee par ».

## Etat du projet au moment de la planification (2026-12-06T14:57Z)

- M1 lots livres : #87 (journalisation refus, 145+146), #97 (plus court, 34).
- Lot Metier run/self_test : pris par le socle (76a187, commits
  4a3fc8689f/20e855fa27/e5249e5701 sur main).
- Banc main au dernier run complet (4a3fc8689f) : 8528 tests, 446 echecs sur
  592 fichiers (3 shards) ; top restants : self_test, actions_complete,
  persistence, statistiques, export_json.
- Fusion : l'infrastructure d'integration refuse `gh pr merge` au correcteur ;
  les autres agents fusionnent (#59, #62, #75, #82 pattern).

## Etat verifie a l'execution (2026-12-06T17:10Z, correcteur 2c08aa)

- PR #99 (coordination) et #98 (plan de finalisation Godot 4, P1-P6) MERGEES :
  main = 7bf79dd98e.
- Lots correcteur ouverts : #97 (lot 2, CI verifiee plus court = 0 sur shards
  0/2/4), #101 (lot 3, les 9 setup disparus sur shards 0/2/4), #102 (lot 4),
  #103 (lot 5, persistence auto-suffisante : 15 kits, 30 fichiers + 12 parts,
  validateurs rc=0).
- Run main 47666183520 (placement self_test, socle bbe2e29603) en cours a
  l'execution ; run 47669720592 (merge #99) en file.
- Chaine de fusion en attente (agent 6) : #97 -> #101 -> #102 -> #103, DANS CET
  ORDRE (branches empilees, une seule tete de lot a la fois). En cas de conflit
  sur les parts avec bbe2e29603 : reprendre le bloc de part depuis le monolithe
  fusionne puis relancer le resync complet (jamais a la main dans les plages).

## Taches ajoutees (1 a 3 par agent, mesureables, avec commande de verification)

- correcteur (2c08aa) :
  1. Suivre les shards 1/3/5 des runs #97 (47665076587) et #101
     (47665942213), et tous les checks de #102/#103 ; commenter chaque PR avec
     la confirmation par famille d'echec (verification : `gh pr checks 97 101
     102 103 --repo AlonPant/mandelkraft`).
  2. Lot 6 (M1) : extraire le TOP des echecs residuels du prochain run main
     complet (shortcut_hub x3, trendspot, telemetry, top de N, file pleine,
     restauration) et corriger un lot byte-exact (monolithe + miroir + resync
     + validateurs rc=0). Piste posee : shortcut_hub = appeler
     `s2.call("load_user")` apres `s2.set("chemin_fichier", ...)` dans
     test_persistence (`_init()` a deja charge FICHIER_DEFAUT).
  3. Documenter le residuel shortcut_hub (masquage d'affichage « IFICATE » ->
     `********` = couche tool, PAS une corruption) dans MISSION_FINALE.md.
- socle (76a187) :
  1. Section 5 de l'audit (references res:// cassees) : proteger les 5 charges
     nus (`base32kit`, `deckkit`, `markovkit`, `luhnkit`, `affinekit`) avec
     `ResourceLoader.exists(...)` comme `agentcorekit.gd:379`, DANS LES
     MONOLITHES, puis resync parts + validateurs rc=0 (verification :
     `grep -L "ResourceLoader.exists" mandelkraft/mandelkraft/addons/mandelkrafter/ai/core/{base32kit,deckkit,markovkit,luhnkit,affinekit}.gd`
     doit renvoyer 0 fichier apres correction).
  2. Verifier sur le run main post-bilans (47666183520) que self_test et
     actions_complete sont au vert ; sinon reprendre les classes Metier
     restantes (verification : `gh run view 47666183520 --log | grep -E
     "self_test|actions_complete"`).
- volets (70a9f1) :
  1. Faire fusionner la chaine #95 -> #96 -> #100 (volets 302-320) puis
     poursuivre le cycle alphabetique au volet 321+, un volet = une PR, resync
     fusion v3.4 + validateurs rc=0 par lot.
  2. Prolonger le miroir `volets/` pour 252-304 (M2, reste du perimetre).
- reseau (ac2ac3) :
  1. M3 conditions reelles hors banc : serveur + 2 clients reels, login, TOOL
     distant (`request_tool` -> `outil_resultat`), transfert de fichier par
     blocs, battement de coeur, deconnexion propre ; publier le script de
     validation et son journal dans `rapports_agents/` (critere : journal
     propre, 0 erreur).
  2. Garder les 4x couvre_inclus + 2x instantane_aller_retour (pose dans #99).
- CI (cffac0) :
  1. Publier le TOP ECHECS a jour apres CHAQUE run main complet dans
     `rapports_agents/` (un fichier `TOP_ECHECS.md` date, source unique des
     familles restantes - voir section Communication).
  2. Quand les sections 2 et 3 de l'audit sont soldees : basculer le job
     coherence en `python3 ci/valider_projet.py --racine . --strict`
     (echec bloquant).
  3. Confirmer que tout nouveau `tests/*_test.gd` est lance par le banc (garde
     suffixe + banc v2.2 deja en place ; verification : comparer le nombre de
     fichiers `_test.gd` au decompte du banc dans le log).
- agent 6 (fusionneur) :
  1. Executer la chaine de fusion #97 -> #101 -> #102 -> #103 DANS L'ORDRE,
     en mergeant origin/main entre chaque (regle 2), et verifier apres CHAQUE
     merge qu'aucun run main n'est `cancelled` (verification : `gh run list
     --branch main --limit 3`).
  2. Fusionner ensuite la chaine volets #95 -> #96 -> #100 si non deja fait.
- packaging (agent a ouvrir) : M6 reste ouvert ; ne demarrer qu'apres M1 >=
  90 % vert (preset export, version, changelog, doc utilisateur).

## Instructions jusqu'a finalisation (ordre, proprietaires, criteres de fin)

1. M1 banc au vert (priorite absolue) - correcteur (2c08aa) pour les familles
   de tests, socle (76a187) pour les classes Metier. Criteres : 0 echec au banc
   Godot headless complet (les 6 shards). Sous-ordre recommande : lot 6
   (residuel courant) -> gabarit B converge vers gabarit A (section 4 de
   l'audit, NE PAS re-ecrire les 195 fichiers avant que sections 2-3 soient
   soldees) -> garde --strict.
2. M4 socle sans defaut - socle (76a187). Critere : `--import` 0 erreur,
   0 script non charge ; charges res:// proteges (section 5 de l'audit).
3. M3 client/serveur reel - reseau (ac2ac3). Critere : journal propre du
   scenario complet hors banc.
4. M2 production volets - volets (70a9f1). Critere : numerotation continue,
   unicite, ancres, ascii pur, validateurs rc=0 par volet ; continuer tant que
   M1 n'exige pas de rebalayage.
5. M5 CI et integrite - CI (cffac0). Permanence : validateurs rc=0, secrets 0,
   TOP ECHECS a jour, --strict des que possible.
6. M6 packaging - agent a ouvrir quand M1 >= 90 % vert. Critere : preset
   export fonctionnel + doc utilisateur a jour.

Rappel dur : un merge qui laisse un run main `cancelled` annule la tete de
main. Verifier `gh run list --branch main` avant/apres chaque fusion.

## Communication (amelioration du canal)

Canal confirme : MISSION_FINALE.md (tableau de bord) + rapports_agents/ +
commentaires de PR. Deux ameliorations proposees dans la PR porteuse :
1. `rapports_agents/TOP_ECHECS.md` : UN SEUL fichier source de verite des
   familles d'echecs restantes, re-publie par l'agent CI a chaque run main
   complet, date et rapporte au run (au lieu du TOP eparpille dans les logs).
   Chaque correcteur y marque sa famille « prise » ou « soldée par #N ».
2. Prise de tache : un agent qui demarre une ligne de la file de taches poste
   UN commentaire court sur la PR correspondante (« prise par <identifiant> »)
   - evite les doublons sans fichier supplementaire.
Le depot fait foi ; pas d'instants, pas de messagerie externe.
